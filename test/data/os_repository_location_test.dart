import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/repositories/os_repository.dart';
import 'package:hydra/data/services/os_api_service.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';

Response<dynamic> _ok([dynamic data]) => Response<dynamic>(
      requestOptions: RequestOptions(path: '/'),
      statusCode: 200,
      data: data ?? <String, dynamic>{},
    );

DioException _sinRed() => DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.connectionError,
    );

DioException _rechazo(int statusCode) => DioException(
      requestOptions: RequestOptions(path: '/'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/'),
        statusCode: statusCode,
      ),
    );

class _FakeApi implements OsApiService {
  _FakeApi({this.error});

  DioException? error;
  final List<String> log = [];
  final List<Map<String, dynamic>> ubicaciones = [];

  @override
  Future<Response> getOrden(int ordenId) async => _ok({
        'id': ordenId,
        'estado_orden': 'EN_PROCESO',
      });

  @override
  Future<Response> iniciarOrden(int ordenId) async {
    log.add('iniciar:$ordenId');
    return _ok({'id': ordenId, 'estado_orden': 'EN_PROCESO'});
  }

  @override
  Future<Response> registrarUbicacion(
      int ordenId, Map<String, dynamic> body) async {
    log.add('ubicacion:$ordenId');
    ubicaciones.add(body);
    if (error != null) throw error!;
    return _ok({'id': ordenId});
  }

  @override
  Future<Response> finalizarOrden(
      int ordenId, Map<String, dynamic> body) async {
    log.add('finalizar:$ordenId');
    return _ok({'id': ordenId, 'estado_orden': 'COMPLETADO'});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStorage implements SyncQueueStorageService {
  _FakeStorage({
    this.pendingReports = const [],
    this.pendingStarts = const [],
    this.pendingLocations = const [],
  });

  final List<Map<String, dynamic>> pendingReports;
  final List<Map<String, dynamic>> pendingStarts;
  final List<Map<String, dynamic>> pendingLocations;

  Map<String, dynamic>? savedLocation;
  final Set<int> locationsSynced = {};
  final List<String> log = [];

  @override
  Future<List<Map<String, dynamic>>> getPending() async => pendingReports;

  @override
  Future<List<Map<String, dynamic>>> getPendingOrderStarts() async =>
      pendingStarts;

  @override
  Future<List<Map<String, dynamic>>> getPendingOrderLocations() async =>
      pendingLocations;

  @override
  Future<void> savePendingOrderLocation({
    required int osId,
    required double latitud,
    required double longitud,
    required String capturadaEn,
  }) async {
    savedLocation = {
      'os_id': osId,
      'latitud': latitud,
      'longitud': longitud,
      'capturada_en': capturadaEn,
    };
  }

  @override
  Future<void> markOrderLocationSynced(int osId) async {
    locationsSynced.add(osId);
    log.add('location-synced:$osId');
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingOrderProgress() async => [];

  @override
  Future<void> markOrderProgressSynced(int osId) async {}

  @override
  Future<void> clearUploadedEvidence(int osId) async {}

  @override
  Future<void> markOrderStartSynced(int osId) async {
    log.add('start-synced:$osId');
  }

  @override
  Future<void> markSynced(int osId) async {
    log.add('report-synced:$osId');
  }

  @override
  Future<void> upsertAssignedOrderCache(Map<String, dynamic> order) async {}

  @override
  Future<void> updatePendingProblemPhotos(int osId, String paths) async {}

  @override
  Future<void> updatePendingSolutionPhotos(int osId, String paths) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _reporte(int osId) => {
      'os_id': osId,
      'insumos_utilizados': null,
      'observaciones_gasfitero': null,
      'ruta_carpeta_evidencias': null,
      'trabajo_ejecutado': null,
      'problemas': null,
      'soluciones': null,
      'comentarios_instrucciones': null,
      'latitud': -12.5,
      'longitud': -69.1,
      'fotos_problema_urls': null,
      'fotos_solucion_urls': null,
      'fecha_ejecucion_inicio': null,
      'fecha_ejecucion_fin': null,
    };

void main() {
  test('con red envía el punto y no deja cola', () async {
    final api = _FakeApi();
    final storage = _FakeStorage();
    final repo = OsRepository(osApiService: api, syncQueueStorage: storage);

    await repo.sendLocation(7, -12.5, -69.1, '2026-12-04T16:46:39Z');

    expect(api.ubicaciones, [
      {
        'latitud': -12.5,
        'longitud': -69.1,
        'capturada_en': '2026-12-04T16:46:39Z',
      }
    ]);
    expect(storage.savedLocation, isNull);
    expect(storage.locationsSynced, contains(7));
  });

  test('sin red guarda el punto en la cola', () async {
    final api = _FakeApi(error: _sinRed());
    final storage = _FakeStorage();
    final repo = OsRepository(osApiService: api, syncQueueStorage: storage);

    await repo.sendLocation(7, -12.5, -69.1, '2026-12-04T16:46:39Z');

    expect(storage.savedLocation, {
      'os_id': 7,
      'latitud': -12.5,
      'longitud': -69.1,
      'capturada_en': '2026-12-04T16:46:39Z',
    });
    expect(storage.locationsSynced, isEmpty);
  });

  test('un rechazo del servidor no se reintenta', () async {
    final api = _FakeApi(error: _rechazo(400));
    final storage = _FakeStorage();
    final repo = OsRepository(osApiService: api, syncQueueStorage: storage);

    await repo.sendLocation(7, -12.5, -69.1, '2026-12-04T16:46:39Z');

    expect(storage.savedLocation, isNull);
    expect(storage.locationsSynced, contains(7));
  });

  test(
      'la sincronización envía el inicio, luego la ubicación y luego el cierre',
      () async {
    final api = _FakeApi();
    final storage = _FakeStorage(
      pendingStarts: [
        {
          'os_id': 7,
          'started_at': '2026-12-04T16:40:00Z',
          'status': 'PENDING_SYNC',
          'created_at': '2026-12-04T16:40:00Z',
        }
      ],
      pendingLocations: [
        {
          'os_id': 7,
          'latitud': -12.5,
          'longitud': -69.1,
          'capturada_en': '2026-12-04T16:46:39Z',
          'status': 'PENDING_SYNC',
          'created_at': '2026-12-04T16:46:39Z',
        }
      ],
      pendingReports: [_reporte(7)],
    );
    final repo = OsRepository(osApiService: api, syncQueueStorage: storage);

    await repo.triggerSync();

    expect(api.log, ['iniciar:7', 'ubicacion:7', 'finalizar:7']);
    expect(api.ubicaciones.single['capturada_en'], '2026-12-04T16:46:39Z');
    expect(storage.locationsSynced, contains(7));
  });
}
