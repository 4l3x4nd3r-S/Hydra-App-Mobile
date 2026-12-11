import 'package:dio/dio.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/repositories/os_repository.dart';
import 'package:hydra/data/services/os_api_service.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

/// API falsa: cada foto subida recibe la URL `https://s/<ruta local>`.
class _FakeApi implements OsApiService {
  DioException? error;
  final List<String> subidas = [];
  final List<Map<String, dynamic>> avances = [];
  final List<Map<String, dynamic>> cierres = [];

  @override
  Future<Response> uploadImage(String filePath,
      {int? osId, String? categoria}) async {
    if (error != null) throw error!;
    subidas.add('$categoria:$filePath');
    return _ok({'url': 'https://s/$filePath'});
  }

  @override
  Future<Response> registrarAvance(
      int ordenId, Map<String, dynamic> body) async {
    if (error != null) throw error!;
    avances.add(body);
    return _ok({'id': ordenId});
  }

  @override
  Future<Response> getOrden(int ordenId) async =>
      _ok({'id': ordenId, 'estado_orden': 'EN_PROCESO'});

  @override
  Future<Response> iniciarOrden(int ordenId) async =>
      _ok({'id': ordenId, 'estado_orden': 'EN_PROCESO'});

  @override
  Future<Response> finalizarOrden(
      int ordenId, Map<String, dynamic> body) async {
    cierres.add(body);
    return _ok({'id': ordenId, 'estado_orden': 'COMPLETADO'});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeApi api;
  late SyncQueueStorageService storage;
  late OsRepository repo;

  late Directory carpeta;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // Carpeta propia: otros tests usan la misma base y corren en paralelo.
    carpeta = await Directory.systemTemp.createTemp('hydra_avance_');
    await databaseFactory.setDatabasesPath(carpeta.path);
  });

  tearDownAll(() async {
    try {
      await carpeta.delete(recursive: true);
    } on FileSystemException {
      // En Windows la base puede seguir abierta: la carpeta es temporal.
    }
  });

  setUp(() async {
    await databaseFactory
        .deleteDatabase(join(await getDatabasesPath(), 'hydra_offline.db'));
    api = _FakeApi();
    storage = SyncQueueStorageService();
    repo = OsRepository(osApiService: api, syncQueueStorage: storage);
  });

  test('con red sube las fotos del problema y registra el avance', () async {
    await repo.sendProgress(7, fotosProblema: ['/a.jpg', '/b.jpg']);

    expect(api.subidas, ['problemas:/a.jpg', 'problemas:/b.jpg']);
    expect(api.avances, [
      {
        'fotos_problema_urls': ['https://s//a.jpg', 'https://s//b.jpg'],
      }
    ]);
    expect(await storage.getPendingOrderProgress(), isEmpty);
  });

  test('una foto ya enviada no se vuelve a subir', () async {
    await repo.sendProgress(7, fotosProblema: ['/a.jpg']);
    await repo.sendProgress(7, fotosProblema: ['/a.jpg', '/b.jpg']);

    expect(api.subidas, ['problemas:/a.jpg', 'problemas:/b.jpg']);
    expect(api.avances.last['fotos_problema_urls'],
        ['https://s//a.jpg', 'https://s//b.jpg']);
  });

  test('sin red guarda el avance y lo junta con el siguiente paso', () async {
    api.error = _sinRed();
    await repo.sendProgress(7, fotosProblema: ['/a.jpg']);
    await repo.sendProgress(7, trabajoEjecutado: 'Cambio de abrazadera');

    final cola = await storage.getPendingOrderProgress();
    expect(cola, hasLength(1));
    expect(cola.single['fotos_problema'], '/a.jpg');
    expect(cola.single['trabajo_ejecutado'], 'Cambio de abrazadera');

    // Vuelve la red: la sincronización manda todo junto.
    api.error = null;
    await repo.triggerSync();

    expect(api.avances, [
      {
        'fotos_problema_urls': ['https://s//a.jpg'],
        'trabajo_ejecutado': 'Cambio de abrazadera',
      }
    ]);
    expect(await storage.getPendingOrderProgress(), isEmpty);
  });

  test('un rechazo del servidor no se reintenta', () async {
    api.error = _rechazo(400);
    await repo.sendProgress(7, trabajoEjecutado: 'x');

    expect(await storage.getPendingOrderProgress(), isEmpty);
  });

  test('con el inicio pendiente espera a la sincronización', () async {
    await storage.savePendingOrderStart(
        osId: 7, startedAt: '2026-12-07T13:00:00Z');

    await repo.sendProgress(7, trabajoEjecutado: 'x');

    expect(api.avances, isEmpty);
    expect(await storage.getPendingOrderProgress(), hasLength(1));
  });

  test('el cierre reutiliza las fotos ya subidas como avance', () async {
    await repo.sendProgress(7,
        fotosProblema: ['/a.jpg'], fotosSolucion: ['/c.jpg']);
    await storage.insertPending(
      osId: 7,
      fotosProblemaUrls: '/a.jpg',
      fotosSolucionUrls: '/c.jpg',
    );

    await repo.triggerSync();

    expect(api.subidas, ['problemas:/a.jpg', 'soluciones:/c.jpg']);
    expect(api.cierres.single['fotos_problema_urls'], ['https://s//a.jpg']);
    expect(api.cierres.single['fotos_solucion_urls'], ['https://s//c.jpg']);
    expect(await storage.getUploadedEvidenceUrl('/a.jpg'), isNull);
  });
}
