// HYD-DEF-06: el cierre sin red termina sin avisar que no se envió.
// Usa el repositorio, el caso de uso y SQLite reales; solo la API es falsa.
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/repositories/os_repository.dart';
import 'package:hydra/data/services/os_api_service.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';
import 'package:hydra/domain/use_cases/save_os_report_use_case.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _ApiSinRed implements OsApiService {
  int intentos = 0;
  @override
  Future<Response> getOrden(int id) async => throw _sinRed();
  @override
  Future<Response> finalizarOrden(int id, Map<String, dynamic> body) async {
    intentos++;
    throw _sinRed();
  }

  DioException _sinRed() => DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.connectionError);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('un cierre sin red debe avisar que quedó pendiente', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final carpeta = await Directory.systemTemp.createTemp('hydra_def06');
    await databaseFactory.setDatabasesPath(carpeta.path);
    final api = _ApiSinRed();
    final repo = OsRepository(
        osApiService: api, syncQueueStorage: SyncQueueStorageService());
    Object? aviso;
    try {
      await SaveOsReportUseCase(osRepository: repo)
          .call(osId: 7, trabajoEjecutado: 'Cambio de abrazadera');
    } catch (e) {
      aviso = e;
    }
    // El dato no se pierde: queda en la cola.
    expect(api.intentos, 1);
    expect(await repo.getPendingReports(), hasLength(1));
    // Pero la pantalla solo distingue este caso si recibe un error.
    expect(aviso, isA<CierrePendienteException>(),
        reason: 'La vista mostrará "finalizada y enviada"');
  });
}
