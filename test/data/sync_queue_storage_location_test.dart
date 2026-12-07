import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<String> _dbPath() async =>
    join(await getDatabasesPath(), 'hydra_offline.db');

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await databaseFactory.deleteDatabase(await _dbPath());
  });

  test('la migración de 10 a 11 crea la tabla sin perder la cola', () async {
    final path = await _dbPath();
    final vieja = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 10,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE offline_sync_queue (
              os_id INTEGER PRIMARY KEY,
              insumos_utilizados TEXT,
              observaciones_gasfitero TEXT,
              ruta_carpeta_evidencias TEXT,
              trabajo_ejecutado TEXT,
              problemas TEXT,
              soluciones TEXT,
              comentarios_instrucciones TEXT,
              latitud REAL,
              longitud REAL,
              fotos_problema_urls TEXT,
              fotos_solucion_urls TEXT,
              fecha_ejecucion_inicio TEXT,
              fecha_ejecucion_fin TEXT,
              pasos_confirmados TEXT,
              status TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE session_store (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    await vieja.insert('offline_sync_queue', {
      'os_id': 7,
      'status': 'DRAFT',
      'created_at': '2026-12-04T10:00:00Z',
    });
    await vieja.close();

    final servicio = SyncQueueStorageService();
    final db = await servicio.database;

    final tablas = await db.query(
      'sqlite_master',
      where: "type = 'table' AND name = ?",
      whereArgs: ['offline_order_locations'],
    );
    expect(tablas, hasLength(1));

    final columnas = await db.rawQuery('PRAGMA table_info(offline_sync_queue)');
    expect(
      columnas.map((c) => c['name']),
      containsAll(['pasos_confirmados', 'ubicacion_capturada_en']),
    );

    final cola = await db.query('offline_sync_queue');
    expect(cola, hasLength(1));
    expect(cola.single['os_id'], 7);

    await db.close();
  });

  test('registrar dos veces sin red deja una sola fila con el último punto',
      () async {
    final servicio = SyncQueueStorageService();

    await servicio.savePendingOrderLocation(
      osId: 7,
      latitud: -12.5,
      longitud: -69.1,
      capturadaEn: '2026-12-04T16:40:00Z',
    );
    await servicio.savePendingOrderLocation(
      osId: 7,
      latitud: -12.6,
      longitud: -69.2,
      capturadaEn: '2026-12-04T16:46:39Z',
    );

    final filas = await servicio.getPendingOrderLocations();
    expect(filas, hasLength(1));
    expect(filas.single['latitud'], -12.6);
    expect(filas.single['longitud'], -69.2);
    expect(filas.single['capturada_en'], '2026-12-04T16:46:39Z');

    await (await servicio.database).close();
  });

  test('marcar como sincronizada borra la fila pendiente', () async {
    final servicio = SyncQueueStorageService();
    await servicio.savePendingOrderLocation(
      osId: 7,
      latitud: -12.5,
      longitud: -69.1,
      capturadaEn: '2026-12-04T16:46:39Z',
    );

    await servicio.markOrderLocationSynced(7);

    expect(await servicio.getPendingOrderLocations(), isEmpty);
    await (await servicio.database).close();
  });
}
