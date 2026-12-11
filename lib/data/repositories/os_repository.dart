import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import '../models/os_dto.dart';
import '../models/cuadrilla_dto.dart';
import '../models/gasfitero_dto.dart';
import '../models/responsable_dto.dart';
import '../services/os_api_service.dart';
import '../services/sync_queue_storage_service.dart';
import '../../domain/models/os.dart';
import '../../domain/models/cuadrilla.dart';
import '../../domain/models/gasfitero.dart';
import '../../domain/models/reclamo.dart';
import '../../domain/models/pending_sync_report.dart';
import '../../domain/models/os_start_result.dart';

import '../models/reclamo_dto.dart';

class OsRepository {
  final OsApiService _osApiService;
  final SyncQueueStorageService _syncQueueStorage;

  final StreamController<void> _syncController =
      StreamController<void>.broadcast();

  Stream<void> get syncStream => _syncController.stream;

  Completer<void>? _activeSync;

  /// Los envíos de avance van uno detrás de otro: así cada uno lee de la
  /// cola el estado más reciente y no se pisan entre sí.
  Future<void> _colaAvance = Future<void>.value();
  String? _lastSyncErrorMessage;

  String? get lastSyncErrorMessage => _lastSyncErrorMessage;

  OsRepository({
    required OsApiService osApiService,
    required SyncQueueStorageService syncQueueStorage,
  })  : _osApiService = osApiService,
        _syncQueueStorage = syncQueueStorage;

  Future<List<Os>> getAssignedOrders() async {
    try {
      final response = await _osApiService.getOrdenes();
      if (response.statusCode == 200 && response.data is List) {
        final rawOrders = (response.data as List)
            .map((json) => Map<String, dynamic>.from(json as Map))
            .toList();
        final pendingStarts = await _syncQueueStorage.getPendingOrderStarts();
        final startsByOrder = {
          for (final start in pendingStarts)
            start['os_id'] as int: start['started_at'] as String,
        };
        for (final order in rawOrders) {
          final startedAt = startsByOrder[order['id']];
          final serverStatus = order['estado_orden']?.toString().toUpperCase();
          if (startedAt != null && serverStatus == 'ASIGNADO') {
            order['estado_orden'] = 'EN_PROCESO';
            order['fecha_ejecucion_inicio'] = startedAt;
          }
        }
        await _syncQueueStorage.replaceAssignedOrdersCache(rawOrders);
        return rawOrders.map(OsDto.fromJson).map(_toDomain).toList();
      }
    } catch (_) {
      // Sin conexión: se utiliza la última bandeja guardada localmente.
    }

    final cachedOrders = await _syncQueueStorage.getAssignedOrdersCache();
    return cachedOrders.map(OsDto.fromJson).map(_toDomain).toList();
  }

  Future<OsStartResult> startOrder(int ordenId) async {
    final startedAt = DateTime.now().toUtc().toIso8601String();
    // Es una ejecución nueva: si quedó un borrador de una ejecución anterior
    // (O.S. reprogramada), su hora de inicio ya no vale.
    await _syncQueueStorage.clearDraftStart(ordenId);
    try {
      final response = await _osApiService.iniciarOrden(ordenId);
      if (response.data is Map) {
        await _syncQueueStorage.upsertAssignedOrderCache(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      await _syncQueueStorage.markOrderStartSynced(ordenId);
      return OsStartResult(startedAt: startedAt, queuedOffline: false);
    } on DioException catch (error) {
      if (error.response != null) rethrow;

      await _syncQueueStorage.savePendingOrderStart(
        osId: ordenId,
        startedAt: startedAt,
      );
      await _syncQueueStorage.markCachedOrderStarted(
        osId: ordenId,
        startedAt: startedAt,
      );
      _syncController.add(null);
      return OsStartResult(startedAt: startedAt, queuedOffline: true);
    }
  }

  /// Envía al backend el punto confirmado en el Paso 1. Nunca lanza: si no
  /// hay red se guarda en la cola; si el servidor lo rechaza (400/403/404) se
  /// descarta porque la O.S. se reprogramó o anuló y el cierre manda la
  /// ubicación de todas formas.
  Future<void> sendLocation(
    int osId,
    double lat,
    double lon,
    String capturadaEn,
  ) async {
    try {
      await _osApiService.registrarUbicacion(osId, {
        'latitud': lat,
        'longitud': lon,
        'capturada_en': capturadaEn,
      });
      await _syncQueueStorage.markOrderLocationSynced(osId);
    } on DioException catch (e) {
      if (e.response != null) {
        await _syncQueueStorage.markOrderLocationSynced(osId);
        return;
      }
      await _syncQueueStorage.savePendingOrderLocation(
        osId: osId,
        latitud: lat,
        longitud: lon,
        capturadaEn: capturadaEn,
      );
      _syncController.add(null);
    }
  }

  /// Envía al backend el avance confirmado (fotos del problema, de la
  /// solución y trabajo realizado) para que el supervisor lo vea en la web
  /// antes del cierre. Solo se mandan los campos no nulos. Nunca lanza: lo
  /// que no se pueda enviar queda en la cola y sale en la próxima
  /// sincronización; el cierre manda todo de todas formas.
  Future<void> sendProgress(
    int osId, {
    List<String>? fotosProblema,
    List<String>? fotosSolucion,
    String? trabajoEjecutado,
    String? codigoMedidorNuevo,
  }) {
    final envio = _colaAvance.then((_) async {
      try {
        await _syncQueueStorage.savePendingOrderProgress(
          osId: osId,
          fotosProblema: fotosProblema?.join(','),
          fotosSolucion: fotosSolucion?.join(','),
          trabajoEjecutado: trabajoEjecutado,
          codigoMedidorNuevo: codigoMedidorNuevo,
        );
        // Si el inicio aún no llegó, el backend rechazaría el avance: espera
        // a la sincronización, que manda primero el inicio.
        final inicios = await _syncQueueStorage.getPendingOrderStarts();
        if (inicios.any((row) => row['os_id'] == osId)) {
          _syncController.add(null);
          return;
        }
        final pendientes = await _syncQueueStorage.getPendingOrderProgress();
        for (final row in pendientes.where((r) => r['os_id'] == osId)) {
          if (!await _enviarAvance(row)) _syncController.add(null);
        }
      } catch (_) {
        // El avance es solo para monitoreo: un fallo no debe molestar al
        // gasfitero ni bloquear el formulario.
      }
    });
    _colaAvance = envio;
    return envio;
  }

  /// Sube las fotos que falten y registra el avance. Devuelve `false` si no
  /// hubo red (la fila queda en la cola para reintentar).
  Future<bool> _enviarAvance(Map<String, dynamic> row) async {
    final osId = row['os_id'] as int;
    try {
      final body = <String, dynamic>{};
      final problema = row['fotos_problema'] as String?;
      if (problema != null) {
        body['fotos_problema_urls'] =
            await _subirFotos(osId, problema, 'problemas');
      }
      final solucion = row['fotos_solucion'] as String?;
      if (solucion != null) {
        body['fotos_solucion_urls'] =
            await _subirFotos(osId, solucion, 'soluciones');
      }
      final trabajo = row['trabajo_ejecutado'] as String?;
      if (trabajo != null) body['trabajo_ejecutado'] = trabajo;
      final medidor = row['codigo_medidor_nuevo'] as String?;
      if (medidor != null && medidor.trim().isNotEmpty) {
        body['codigo_medidor_nuevo'] = medidor.trim();
      }

      if (body.isNotEmpty) await _osApiService.registrarAvance(osId, body);
      await _syncQueueStorage.markOrderProgressSynced(osId);
      return true;
    } on DioException catch (e) {
      if (e.response != null) {
        // Rechazado (O.S. reprogramada, anulada o foto inválida): no se
        // reintenta. El cierre manda todo de todas formas.
        await _syncQueueStorage.markOrderProgressSynced(osId);
        return true;
      }
      return false;
    } on StateError {
      return false;
    }
  }

  Future<List<String>> _subirFotos(
      int osId, String rawPaths, String categoria) async {
    if (rawPaths.trim().isEmpty) return const [];
    final urls = <String>[];
    for (final path in rawPaths.split(',')) {
      urls.add(await _subirFoto(osId, path, categoria));
    }
    return urls;
  }

  /// Sube una foto una sola vez: si ya se subió al confirmar un paso, se
  /// reutiliza la URL guardada.
  Future<String> _subirFoto(int osId, String path, String categoria) async {
    if (path.startsWith('/uploads') || path.startsWith('http')) return path;
    final yaSubida = await _syncQueueStorage.getUploadedEvidenceUrl(path);
    if (yaSubida != null) return yaSubida;
    final url = await uploadImage(path, osId: osId, categoria: categoria);
    if (url == null) {
      throw StateError('No se pudo subir una fotografía pendiente.');
    }
    await _syncQueueStorage.saveUploadedEvidenceUrl(
      osId: osId,
      localPath: path,
      url: url,
    );
    return url;
  }

  Future<String?> uploadImage(String filePath,
      {int? osId, String? categoria}) async {
    final response = await _osApiService.uploadImage(filePath,
        osId: osId, categoria: categoria);
    final statusCode = response.statusCode;
    if (statusCode != null && statusCode >= 200 && statusCode < 300) {
      return response.data['url'] as String;
    }
    return null;
  }

  Future<void> saveReportOffline({
    required int osId,
    String? insumosUtilizados,
    String? observacionesGasfitero,
    String? rutaCarpetaEvidencias,
    String? trabajoEjecutado,
    String? problemas,
    String? soluciones,
    String? comentariosInstrucciones,
    double? latitud,
    double? longitud,
    String? fotosProblemaUrls,
    String? fotosSolucionUrls,
    String? fechaEjecucionInicio,
    String? fechaEjecucionFin,
    String? codigoMedidorNuevo,
  }) async {
    await _syncQueueStorage.insertPending(
      osId: osId,
      insumosUtilizados: insumosUtilizados,
      observacionesGasfitero: observacionesGasfitero,
      rutaCarpetaEvidencias: rutaCarpetaEvidencias,
      trabajoEjecutado: trabajoEjecutado,
      problemas: problemas,
      soluciones: soluciones,
      comentariosInstrucciones: comentariosInstrucciones,
      latitud: latitud,
      longitud: longitud,
      fotosProblemaUrls: fotosProblemaUrls,
      fotosSolucionUrls: fotosSolucionUrls,
      fechaEjecucionInicio: fechaEjecucionInicio,
      fechaEjecucionFin: fechaEjecucionFin,
      codigoMedidorNuevo: codigoMedidorNuevo,
    );
    _syncController.add(null);
  }

  Future<List<PendingSyncReport>> getPendingReports() async {
    final results = await _syncQueueStorage.getPending();
    return results.map((r) => _pendingFromMap(r)).toList();
  }

  Future<void> triggerSync() async {
    final currentSync = _activeSync;
    if (currentSync != null) {
      await currentSync.future;
      return;
    }

    final syncCompleter = Completer<void>();
    _activeSync = syncCompleter;
    _lastSyncErrorMessage = null;

    try {
      await _reconcileServerState();
      await _syncPendingOrderStarts();
      // Después del inicio (el backend exige EN_PROCESO) y antes del cierre.
      await _syncPendingOrderLocations();
      await _syncPendingOrderProgress();
      final pending = await _syncQueueStorage.getPending();
      for (final report in pending) {
        try {
          final osId = report['os_id'] as int;
          final fotosProblema = await _uploadPendingPhotos(
            osId: osId,
            rawPaths: report['fotos_problema_urls'] as String?,
            areProblemPhotos: true,
          );
          final fotosSolucion = await _uploadPendingPhotos(
            osId: osId,
            rawPaths: report['fotos_solucion_urls'] as String?,
            areProblemPhotos: false,
          );

          final medidor = report['codigo_medidor_nuevo'] as String?;
          final response = await _osApiService.finalizarOrden(
            osId,
            {
              'insumos_utilizados': report['insumos_utilizados'],
              'observaciones_gasfitero': report['observaciones_gasfitero'],
              'ruta_carpeta_evidencias': report['ruta_carpeta_evidencias'],
              'trabajo_ejecutado': report['trabajo_ejecutado'],
              'problemas': report['problemas'],
              'soluciones': report['soluciones'],
              'comentarios_instrucciones': report['comentarios_instrucciones'],
              'latitud': report['latitud'],
              'longitud': report['longitud'],
              'fotos_problema_urls': fotosProblema ?? [],
              'fotos_solucion_urls': fotosSolucion ?? [],
              'fecha_ejecucion_inicio': report['fecha_ejecucion_inicio'],
              'fecha_ejecucion_fin': report['fecha_ejecucion_fin'],
              if (medidor != null && medidor.trim().isNotEmpty)
                'codigo_medidor_nuevo': medidor.trim(),
            },
          );

          final statusCode = response.statusCode;
          if (statusCode != null && statusCode >= 200 && statusCode < 300) {
            if (response.data is Map) {
              await _syncQueueStorage.upsertAssignedOrderCache(
                Map<String, dynamic>.from(response.data as Map),
              );
            }
            await _syncQueueStorage.markSynced(osId);
            await _syncQueueStorage.markOrderStartSynced(osId);
            // El cierre ya lleva la ubicación y el avance: no se reenvían.
            await _syncQueueStorage.markOrderLocationSynced(osId);
            await _syncQueueStorage.markOrderProgressSynced(osId);
            await _syncQueueStorage.clearUploadedEvidence(osId);

            // Eliminar los archivos locales para liberar espacio
            final String? rutaEvidencias =
                report['ruta_carpeta_evidencias'] as String?;
            if (rutaEvidencias != null && rutaEvidencias.isNotEmpty) {
              try {
                final dir = Directory(rutaEvidencias);
                if (await dir.exists()) {
                  await dir.delete(recursive: true);
                }
              } catch (_) {
                // Ignorar si no se puede borrar, la app no debe fallar por esto.
              }
            }
          }
        } catch (error) {
          _lastSyncErrorMessage = _describeSyncError(error);
          // La fila permanece PENDING_SYNC para el siguiente intento.
        }
      }
    } finally {
      _syncController.add(null);
      syncCompleter.complete();
      _activeSync = null;
    }
  }

  Future<void> _reconcileServerState() async {
    try {
      final pendingReports = await _syncQueueStorage.getPending();
      final pendingStarts = await _syncQueueStorage.getPendingOrderStarts();
      final pendingLocations =
          await _syncQueueStorage.getPendingOrderLocations();
      final localOrderIds = <int>{
        ...pendingReports.map((row) => row['os_id'] as int),
        ...pendingStarts.map((row) => row['os_id'] as int),
        ...pendingLocations.map((row) => row['os_id'] as int),
      };
      if (localOrderIds.isEmpty) return;

      for (final osId in localOrderIds) {
        final response = await _osApiService.getOrden(osId);
        if (response.statusCode != 200 || response.data is! Map) continue;
        final order = Map<String, dynamic>.from(response.data as Map);

        final serverStatus = order['estado_orden']?.toString().toUpperCase();
        if (serverStatus == 'EN_PROCESO' || serverStatus == 'COMPLETADO') {
          await _syncQueueStorage.markOrderStartSynced(osId);
        }
        if (serverStatus == 'COMPLETADO') {
          await _syncQueueStorage.markSynced(osId);
          await _syncQueueStorage.markOrderLocationSynced(osId);
          await _syncQueueStorage.markOrderProgressSynced(osId);
        }
        await _syncQueueStorage.upsertAssignedOrderCache(order);
      }
    } catch (_) {
      // Sin conexión o sin sesión renovable: la cola permanece intacta.
    }
  }

  Future<void> _syncPendingOrderStarts() async {
    final pendingStarts = await _syncQueueStorage.getPendingOrderStarts();
    for (final start in pendingStarts) {
      final osId = start['os_id'] as int;
      try {
        final response = await _osApiService.iniciarOrden(osId);
        final statusCode = response.statusCode;
        if (statusCode != null && statusCode >= 200 && statusCode < 300) {
          if (response.data is Map) {
            await _syncQueueStorage.upsertAssignedOrderCache(
              Map<String, dynamic>.from(response.data as Map),
            );
          }
          await _syncQueueStorage.markOrderStartSynced(osId);
        }
      } catch (_) {
        // El inicio permanece pendiente y se reintentará antes del reporte.
      }
    }
  }

  Future<void> _syncPendingOrderLocations() async {
    final pendingLocations = await _syncQueueStorage.getPendingOrderLocations();
    for (final location in pendingLocations) {
      final osId = location['os_id'] as int;
      try {
        final response = await _osApiService.registrarUbicacion(osId, {
          'latitud': location['latitud'],
          'longitud': location['longitud'],
          'capturada_en': location['capturada_en'],
        });
        final statusCode = response.statusCode;
        if (statusCode != null && statusCode >= 200 && statusCode < 300) {
          await _syncQueueStorage.markOrderLocationSynced(osId);
        }
      } on DioException catch (e) {
        if (e.response != null) {
          // El servidor lo rechazó (la O.S. se reprogramó o anuló): no se
          // reintenta. El cierre manda la ubicación de todas formas.
          await _syncQueueStorage.markOrderLocationSynced(osId);
        }
        // Sin red: la fila queda para el siguiente intento.
      }
    }
  }

  Future<void> _syncPendingOrderProgress() async {
    // Por la misma cola que los envíos al confirmar un paso.
    final envio = _colaAvance.then((_) async {
      final pendientes = await _syncQueueStorage.getPendingOrderProgress();
      for (final row in pendientes) {
        try {
          await _enviarAvance(row);
        } catch (_) {
          // Un avance con problemas (p. ej. una foto borrada del celular) no
          // debe frenar el envío de los cierres.
        }
      }
    });
    _colaAvance = envio.catchError((_) {});
    await envio;
  }

  Future<List<String>?> _uploadPendingPhotos({
    required int osId,
    required String? rawPaths,
    required bool areProblemPhotos,
  }) async {
    if (rawPaths == null || rawPaths.trim().isEmpty) return null;

    final photos = rawPaths.split(',');

    final uploadTasks = photos.map((path) {
      String categoria = areProblemPhotos ? 'problemas' : 'soluciones';
      if (path.contains('signature_')) {
        categoria = 'firma';
      } else if (path.contains('conformidad_')) {
        // Conformidad del usuario en una O.T.
        categoria = 'conformidad';
      }
      // Las fotos enviadas como avance ya están subidas: se reutiliza la URL.
      return _subirFoto(osId, path, categoria);
    }).toList();

    final uploadedPhotos = await Future.wait(uploadTasks);
    final updatedPaths = uploadedPhotos.join(',');

    if (areProblemPhotos) {
      await _syncQueueStorage.updatePendingProblemPhotos(osId, updatedPaths);
    } else {
      await _syncQueueStorage.updatePendingSolutionPhotos(osId, updatedPaths);
    }

    return uploadedPhotos;
  }

  String _describeSyncError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionTimeout) {
        return 'El servidor tardó demasiado al recibir las evidencias. Vuelva a intentarlo; el progreso guardado no se perderá.';
      }
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        if (statusCode == 422) {
          final data = error.response?.data;
          return 'Error de validación (422): $data';
        }
        return 'El servidor rechazó la sincronización (código $statusCode). Inténtelo nuevamente.';
      }
      return 'No se pudo conectar con el servidor. Verifique que HYDRA tenga acceso a internet.';
    }
    if (error is StateError) {
      return error.message;
    }
    return 'No se pudo sincronizar la O.S. El reporte permanece seguro en el dispositivo.';
  }

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  void startAutoSync() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        triggerSync();
      }
    });
  }

  void dispose() {
    _connectivitySub?.cancel();
    _syncController.close();
  }

  Os _toDomain(OsDto dto) {
    return Os(
      id: dto.id,
      tipoOrden: dto.tipoOrden ?? 'OS',
      numeroOrden: dto.numeroOrden,
      reclamoId: dto.reclamoId,
      supervisorId: dto.supervisorId,
      cuadrillaId: dto.cuadrillaId,
      sectorId: dto.sectorId,
      fechaProgramacion: dto.fechaProgramacion,
      fechaEjecucionInicio: dto.fechaEjecucionInicio,
      fechaEjecucionFin: dto.fechaEjecucionFin,
      estadoOrden: dto.estadoOrden,
      insumosUtilizados: dto.insumosUtilizados,
      observacionesGasfitero: dto.observacionesGasfitero,
      rutaCarpetaEvidencias: dto.rutaCarpetaEvidencias,
      createdAt: dto.createdAt,
      trabajoEjecutado: dto.trabajoEjecutado,
      problemas: dto.problemas,
      soluciones: dto.soluciones,
      comentariosInstrucciones: dto.comentariosInstrucciones,
      latitud: dto.latitud,
      longitud: dto.longitud,
      fotosProblemaUrls: dto.fotosProblemaUrls,
      fotosSolucionUrls: dto.fotosSolucionUrls,
      reclamo: dto.reclamo != null ? _reclamoToDomain(dto.reclamo!) : null,
      cuadrilla:
          dto.cuadrilla != null ? _cuadrillaToDomain(dto.cuadrilla!) : null,
      responsable: dto.responsable != null
          ? _responsableToDomain(dto.responsable!)
          : null,
      codigoMedidorNuevo: dto.codigoMedidorNuevo,
      instalacionAgua: dto.instalacionAgua,
      instalacionDesague: dto.instalacionDesague,
      otroTrabajo: dto.otroTrabajo,
      trabajoAEjecutar: dto.trabajoAEjecutar,
      ubicacion: dto.ubicacion,
      propietario: dto.propietario,
      firmaSupervisorUrl: dto.firmaSupervisorUrl,
      firmaJefeCuadrillaUrl: dto.firmaJefeCuadrillaUrl,
      firmaUsuarioUrl: dto.firmaUsuarioUrl,
      supervisorNombre: dto.supervisorNombre,
    );
  }

  Gasfitero _responsableToDomain(ResponsableDto dto) {
    return Gasfitero(
      id: dto.id,
      nombre: dto.nombre,
      codigoEmpleado: dto.codigoEmpleado,
      cargo: dto.cargo,
    );
  }

  Reclamo _reclamoToDomain(ReclamoDto dto) {
    return Reclamo(
      id: dto.id,
      formato: dto.formato,
      codigoSolicitud: dto.codigoSolicitud,
      fechaRegistro: dto.fechaRegistro,
      canalEntrada: dto.canalEntrada,
      tipoProblema: dto.tipoProblema,
      estado: dto.estado,
      descripcion: dto.descripcion,
      nombreSolicitante: dto.nombreSolicitante,
      direccion: dto.direccion,
      numeroSuministro: dto.numeroSuministro,
      telefono: dto.telefono,
      email: dto.email,
    );
  }

  Cuadrilla _cuadrillaToDomain(CuadrillaDto dto) {
    return Cuadrilla(
      id: dto.id,
      codigoGrupo: dto.codigoGrupo,
      especialidad: dto.especialidad,
      lider: dto.lider != null ? _gasfiteroToDomain(dto.lider!) : null,
      apoyos: dto.apoyos.map(_gasfiteroToDomain).toList(),
      chofer: dto.chofer != null ? _gasfiteroToDomain(dto.chofer!) : null,
    );
  }

  Gasfitero _gasfiteroToDomain(GasfiteroDto dto) {
    return Gasfitero(
      id: dto.id,
      nombre: dto.nombre,
      codigoEmpleado: dto.codigoEmpleado,
      cargo: dto.cargo,
      area: dto.area,
    );
  }

  PendingSyncReport _pendingFromMap(Map<String, dynamic> r) {
    return PendingSyncReport(
      osId: r['os_id'] as int,
      insumosUtilizados: r['insumos_utilizados'] as String?,
      observacionesGasfitero: r['observaciones_gasfitero'] as String?,
      rutaCarpetaEvidencias: r['ruta_carpeta_evidencias'] as String?,
      trabajoEjecutado: r['trabajo_ejecutado'] as String?,
      problemas: r['problemas'] as String?,
      soluciones: r['soluciones'] as String?,
      comentariosInstrucciones: r['comentarios_instrucciones'] as String?,
      latitud: r['latitud'] as double?,
      longitud: r['longitud'] as double?,
      fotosProblemaUrls: r['fotos_problema_urls'] as String?,
      fotosSolucionUrls: r['fotos_solucion_urls'] as String?,
      fechaEjecucionInicio: r['fecha_ejecucion_inicio'] as String?,
      fechaEjecucionFin: r['fecha_ejecucion_fin'] as String?,
      status: r['status'] as String,
      createdAt: r['created_at'] as String,
    );
  }
}
