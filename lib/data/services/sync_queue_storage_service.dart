import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SyncQueueStorageService {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hydra_offline.db');

    return await openDatabase(
      path,
      version: 13,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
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
        ubicacion_capturada_en TEXT,
        codigo_medidor_nuevo TEXT,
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

    await _createAssignedOrdersCache(db);
    await _createPendingOrderStarts(db);
    await _createPendingOrderLocations(db);
    await _createProgressTables(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      await db.execute('DROP TABLE IF EXISTS offline_sync_queue');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS offline_sync_queue (
          os_id INTEGER PRIMARY KEY,
          insumos_utilizados TEXT,
          observaciones_gasfitero TEXT,
          ruta_carpeta_evidencias TEXT,
          status TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute('DROP TABLE IF EXISTS offline_sync_queue');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS offline_sync_queue (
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
          status TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 7) {
      await db.execute('DROP TABLE IF EXISTS offline_sync_queue');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS offline_sync_queue (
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
          status TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 8) {
      await _createAssignedOrdersCache(db);
    }
    if (oldVersion < 9) {
      await _createPendingOrderStarts(db);
    }
    if (oldVersion < 10) {
      // Qué pasos del formulario confirmó el técnico. No se infiere de los
      // datos: el avance solo ocurre cuando se presiona el botón.
      await db.execute(
          'ALTER TABLE offline_sync_queue ADD COLUMN pasos_confirmados TEXT');
    }
    if (oldVersion < 11) {
      // Hora real en que se tomó el GPS del Paso 1. Se guarda en el borrador
      // para no perderla si la app se reinicia antes de confirmar el paso.
      await db.execute(
          'ALTER TABLE offline_sync_queue ADD COLUMN ubicacion_capturada_en TEXT');
      await _createPendingOrderLocations(db);
    }
    if (oldVersion < 12) {
      // Avance (fotos y trabajo) enviado al confirmar cada paso, para que el
      // supervisor lo vea en la web antes del cierre.
      await _createProgressTables(db);
    }
    if (oldVersion < 13) {
      // Número de medidor nuevo que registra el técnico al iniciar una O.T.
      // En el salto 10→13 la tabla de progreso se acaba de crear con la
      // columna; se evita el ALTER duplicado.
      await _agregarColumnaSiFalta(
          db, 'offline_sync_queue', 'codigo_medidor_nuevo');
      await _agregarColumnaSiFalta(
          db, 'offline_order_progress', 'codigo_medidor_nuevo');
    }
  }

  Future<void> _agregarColumnaSiFalta(
    Database db,
    String tabla,
    String columna,
  ) async {
    final columnas = await db.rawQuery('PRAGMA table_info($tabla)');
    if (columnas.any((c) => c['name'] == columna)) return;
    await db.execute('ALTER TABLE $tabla ADD COLUMN $columna TEXT');
  }

  Future<void> _createAssignedOrdersCache(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS assigned_orders_cache (
        os_id INTEGER PRIMARY KEY,
        payload TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createPendingOrderStarts(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS offline_order_starts (
        os_id INTEGER PRIMARY KEY,
        started_at TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createPendingOrderLocations(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS offline_order_locations (
        os_id INTEGER PRIMARY KEY,
        latitud REAL NOT NULL,
        longitud REAL NOT NULL,
        capturada_en TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createProgressTables(Database db) async {
    // Último avance confirmado por O.S. Las fotos van como rutas locales
    // separadas por comas; NULL significa "no se envía ese campo".
    await db.execute('''
      CREATE TABLE IF NOT EXISTS offline_order_progress (
        os_id INTEGER PRIMARY KEY,
        fotos_problema TEXT,
        fotos_solucion TEXT,
        trabajo_ejecutado TEXT,
        codigo_medidor_nuevo TEXT,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    // Fotos ya subidas al servidor: el cierre reutiliza la URL en vez de
    // volver a subir la misma foto.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS uploaded_evidence (
        local_path TEXT PRIMARY KEY,
        os_id INTEGER NOT NULL,
        url TEXT NOT NULL
      )
    ''');
  }

  /// Guarda el avance a enviar. Solo reemplaza los campos no nulos: confirmar
  /// el Paso 3 no borra las fotos del Paso 2 que aún no se enviaron.
  Future<void> savePendingOrderProgress({
    required int osId,
    String? fotosProblema,
    String? fotosSolucion,
    String? trabajoEjecutado,
    String? codigoMedidorNuevo,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      final actual = await txn.query(
        'offline_order_progress',
        where: 'os_id = ?',
        whereArgs: [osId],
      );
      final previo = actual.isEmpty ? const <String, Object?>{} : actual.first;
      await txn.insert(
        'offline_order_progress',
        {
          'os_id': osId,
          'fotos_problema': fotosProblema ?? previo['fotos_problema'],
          'fotos_solucion': fotosSolucion ?? previo['fotos_solucion'],
          'trabajo_ejecutado':
              trabajoEjecutado ?? previo['trabajo_ejecutado'],
          'codigo_medidor_nuevo':
              codigoMedidorNuevo ?? previo['codigo_medidor_nuevo'],
          'status': 'PENDING_SYNC',
          'created_at':
              previo['created_at'] ?? DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<List<Map<String, dynamic>>> getPendingOrderProgress() async {
    final db = await database;
    return db.query(
      'offline_order_progress',
      where: 'status = ?',
      whereArgs: ['PENDING_SYNC'],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markOrderProgressSynced(int osId) async {
    final db = await database;
    await db.delete(
      'offline_order_progress',
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  Future<String?> getUploadedEvidenceUrl(String localPath) async {
    final db = await database;
    final rows = await db.query(
      'uploaded_evidence',
      columns: ['url'],
      where: 'local_path = ?',
      whereArgs: [localPath],
    );
    return rows.isEmpty ? null : rows.first['url'] as String?;
  }

  Future<void> saveUploadedEvidenceUrl({
    required int osId,
    required String localPath,
    required String url,
  }) async {
    final db = await database;
    await db.insert(
      'uploaded_evidence',
      {'local_path': localPath, 'os_id': osId, 'url': url},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearUploadedEvidence(int osId) async {
    final db = await database;
    await db.delete(
      'uploaded_evidence',
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  Future<void> savePendingOrderStart({
    required int osId,
    required String startedAt,
  }) async {
    final db = await database;
    await db.insert(
      'offline_order_starts',
      {
        'os_id': osId,
        'started_at': startedAt,
        'status': 'PENDING_SYNC',
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, dynamic>>> getPendingOrderStarts() async {
    final db = await database;
    return db.query(
      'offline_order_starts',
      where: 'status = ?',
      whereArgs: ['PENDING_SYNC'],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markOrderStartSynced(int osId) async {
    final db = await database;
    await db.delete(
      'offline_order_starts',
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  /// Guarda (o reemplaza) el punto del Paso 1 pendiente de envío. Se usa
  /// ``replace`` y no ``ignore``: si el gasfitero vuelve a registrar, gana el
  /// último punto.
  Future<void> savePendingOrderLocation({
    required int osId,
    required double latitud,
    required double longitud,
    required String capturadaEn,
  }) async {
    final db = await database;
    await db.insert(
      'offline_order_locations',
      {
        'os_id': osId,
        'latitud': latitud,
        'longitud': longitud,
        'capturada_en': capturadaEn,
        'status': 'PENDING_SYNC',
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getPendingOrderLocations() async {
    final db = await database;
    return db.query(
      'offline_order_locations',
      where: 'status = ?',
      whereArgs: ['PENDING_SYNC'],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markOrderLocationSynced(int osId) async {
    final db = await database;
    await db.delete(
      'offline_order_locations',
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  Future<void> insertPending({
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
    final db = await database;
    await db.insert(
      'offline_sync_queue',
      {
        'os_id': osId,
        'insumos_utilizados': insumosUtilizados,
        'observaciones_gasfitero': observacionesGasfitero,
        'ruta_carpeta_evidencias': rutaCarpetaEvidencias,
        'trabajo_ejecutado': trabajoEjecutado,
        'problemas': problemas,
        'soluciones': soluciones,
        'comentarios_instrucciones': comentariosInstrucciones,
        'latitud': latitud,
        'longitud': longitud,
        'fotos_problema_urls': fotosProblemaUrls,
        'fotos_solucion_urls': fotosSolucionUrls,
        'fecha_ejecucion_inicio': fechaEjecucionInicio,
        'fecha_ejecucion_fin': fechaEjecucionFin,
        'codigo_medidor_nuevo': codigoMedidorNuevo,
        'status': 'PENDING_SYNC',
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveDraft({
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
    String? pasosConfirmados,
    String? ubicacionCapturadaEn,
    String? codigoMedidorNuevo,
  }) async {
    final db = await database;
    await db.insert(
      'offline_sync_queue',
      {
        'os_id': osId,
        'insumos_utilizados': insumosUtilizados,
        'observaciones_gasfitero': observacionesGasfitero,
        'ruta_carpeta_evidencias': rutaCarpetaEvidencias,
        'trabajo_ejecutado': trabajoEjecutado,
        'problemas': problemas,
        'soluciones': soluciones,
        'comentarios_instrucciones': comentariosInstrucciones,
        'latitud': latitud,
        'longitud': longitud,
        'fotos_problema_urls': fotosProblemaUrls,
        'fotos_solucion_urls': fotosSolucionUrls,
        'fecha_ejecucion_inicio': fechaEjecucionInicio,
        'fecha_ejecucion_fin': fechaEjecucionFin,
        'pasos_confirmados': pasosConfirmados,
        'ubicacion_capturada_en': ubicacionCapturadaEn,
        'codigo_medidor_nuevo': codigoMedidorNuevo,
        'status': 'DRAFT',
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getDraft(int osId) async {
    final db = await database;
    final results = await db.query(
      'offline_sync_queue',
      where: 'os_id = ? AND status = ?',
      whereArgs: [osId, 'DRAFT'],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  /// Olvida la hora de inicio del borrador sin tocar fotos ni textos.
  /// Se usa al iniciar una nueva ejecución (p. ej. tras una reprogramación),
  /// para que el formulario no muestre el inicio de la ejecución anterior.
  Future<void> clearDraftStart(int osId) async {
    final db = await database;
    await db.update(
      'offline_sync_queue',
      {'fecha_ejecucion_inicio': null},
      where: 'os_id = ? AND status = ?',
      whereArgs: [osId, 'DRAFT'],
    );
  }

  Future<void> deleteDraft(int osId) async {
    final db = await database;
    await db.delete(
      'offline_sync_queue',
      where: 'os_id = ? AND status = ?',
      whereArgs: [osId, 'DRAFT'],
    );
  }

  Future<List<Map<String, dynamic>>> getPending() async {
    final db = await database;
    return await db.query(
      'offline_sync_queue',
      where: 'status = ?',
      whereArgs: ['PENDING_SYNC'],
    );
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await database;
    return await db.query('offline_sync_queue');
  }

  Future<void> markSynced(int osId) async {
    final db = await database;
    await db.delete(
      'offline_sync_queue',
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  Future<void> updatePendingProblemPhotos(int osId, String paths) async {
    final db = await database;
    await db.update(
      'offline_sync_queue',
      {'fotos_problema_urls': paths},
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  Future<void> updatePendingSolutionPhotos(int osId, String paths) async {
    final db = await database;
    await db.update(
      'offline_sync_queue',
      {'fotos_solucion_urls': paths},
      where: 'os_id = ?',
      whereArgs: [osId],
    );
  }

  Future<void> replaceAssignedOrdersCache(
    List<Map<String, dynamic>> orders,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('assigned_orders_cache');
      final batch = txn.batch();
      final updatedAt = DateTime.now().toIso8601String();
      for (final order in orders) {
        final osId = order['id'];
        if (osId is! int) continue;
        batch.insert(
          'assigned_orders_cache',
          {
            'os_id': osId,
            'payload': jsonEncode(order),
            'updated_at': updatedAt,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Map<String, dynamic>>> getAssignedOrdersCache() async {
    final db = await database;
    final rows = await db.query(
      'assigned_orders_cache',
      orderBy: 'os_id ASC',
    );
    return rows.map((row) {
      final decoded = jsonDecode(row['payload'] as String);
      return Map<String, dynamic>.from(decoded as Map);
    }).toList();
  }

  Future<void> upsertAssignedOrderCache(Map<String, dynamic> order) async {
    final osId = order['id'];
    if (osId is! int) return;

    final db = await database;
    await db.insert(
      'assigned_orders_cache',
      {
        'os_id': osId,
        'payload': jsonEncode(order),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> markCachedOrderStarted({
    required int osId,
    required String startedAt,
  }) async {
    final db = await database;
    final rows = await db.query(
      'assigned_orders_cache',
      columns: ['payload'],
      where: 'os_id = ?',
      whereArgs: [osId],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final decoded = jsonDecode(rows.first['payload'] as String);
    final order = Map<String, dynamic>.from(decoded as Map);
    order['estado_orden'] = 'EN_PROCESO';
    order['fecha_ejecucion_inicio'] = startedAt;
    await upsertAssignedOrderCache(order);
  }

  Future<void> clearAssignedOrdersCache() async {
    final db = await database;
    await db.delete('assigned_orders_cache');
  }
}
