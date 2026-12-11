import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/repositories/os_repository.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/domain/use_cases/save_os_report_use_case.dart';
import 'package:hydra/ui/features/os_execution/view_models/os_execution_view_model.dart';

class _FakeSaveReport implements SaveOsReportUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStorage implements SyncQueueStorageService {
  @override
  Future<Map<String, dynamic>?> getDraft(int osId) async => null;

  @override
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
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepo implements OsRepository {
  final List<Map<String, dynamic>> avances = [];

  @override
  Future<void> sendLocation(
          int osId, double lat, double lon, String capturadaEn) async {}

  @override
  Future<void> sendProgress(
    int osId, {
    List<String>? fotosProblema,
    List<String>? fotosSolucion,
    String? trabajoEjecutado,
    String? codigoMedidorNuevo,
  }) async {
    avances.add({
      'os': osId,
      if (fotosProblema != null) 'problema': fotosProblema,
      if (fotosSolucion != null) 'solucion': fotosSolucion,
      if (trabajoEjecutado != null) 'trabajo': trabajoEjecutado,
      if (codigoMedidorNuevo != null) 'medidor': codigoMedidorNuevo,
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<OsExecutionViewModel> _crear(
  _FakeRepo repo, {
  Os os = const Os(id: 7),
}) async {
  final vm = OsExecutionViewModel(
    os: os,
    saveOsReportUseCase: _FakeSaveReport(),
    syncQueueStorageService: _FakeStorage(),
    osRepository: repo,
  );
  await vm.listo;
  return vm;
}

/// Lleva el formulario hasta el paso indicado (sin incluirlo).
Future<void> _avanzarHasta(OsExecutionViewModel vm, int paso) async {
  vm.latitud = -12.5;
  vm.longitud = -69.1;
  vm.confirmarPaso(0);
  if (paso > 1) {
    await vm.agregarFotoProblema('/p1.jpg');
    vm.confirmarPaso(1);
  }
  if (paso > 2) {
    await vm.agregarFotoSolucion('/s1.jpg');
    vm.confirmarPaso(2);
  }
}

void main() {
  test('confirmar las fotos del problema las envía a la web', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    await _avanzarHasta(vm, 1);
    await vm.agregarFotoProblema('/p1.jpg');
    await vm.agregarFotoProblema('/p2.jpg');
    // Antes de confirmar no se envía nada.
    expect(repo.avances, isEmpty);

    expect(vm.confirmarPaso(1), isTrue);

    expect(repo.avances, [
      {
        'os': 7,
        'problema': ['/p1.jpg', '/p2.jpg'],
      }
    ]);
    vm.dispose();
  });

  test('confirmar las fotos de la solución las envía', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    await _avanzarHasta(vm, 2);
    repo.avances.clear();
    await vm.agregarFotoSolucion('/s1.jpg');

    vm.confirmarPaso(2);

    expect(repo.avances.single, {
      'os': 7,
      'solucion': ['/s1.jpg'],
    });
    vm.dispose();
  });

  test('confirmar el trabajo realizado lo envía', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    await _avanzarHasta(vm, 3);
    repo.avances.clear();
    vm.trabajoEjecutadoController.text = '  Cambio de abrazadera  ';

    vm.confirmarPaso(3);

    expect(repo.avances.single, {'os': 7, 'trabajo': 'Cambio de abrazadera'});
    vm.dispose();
  });

  test('agregar o quitar fotos de un paso confirmado actualiza la web',
      () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    await _avanzarHasta(vm, 2);
    repo.avances.clear();

    await vm.agregarFotoProblema('/p2.jpg');
    expect(repo.avances.last['problema'], ['/p1.jpg', '/p2.jpg']);

    vm.removeFotoProblema(0);
    expect(repo.avances.last['problema'], ['/p2.jpg']);
    vm.dispose();
  });

  test('confirmar la ubicación no envía avance en una O.S.', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    await _avanzarHasta(vm, 1);

    expect(repo.avances, isEmpty);
    vm.dispose();
  });

  test('en la O.T. el Paso 1 envía el número de medidor nuevo', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo, os: const Os(id: 7, tipoOrden: 'OT'));
    vm.numeroMedidorController.text = '  MED-1234  ';
    vm.latitud = -12.5;
    vm.longitud = -69.1;

    expect(vm.confirmarPaso(0), isTrue);

    expect(repo.avances.single, {'os': 7, 'medidor': 'MED-1234'});
    vm.dispose();
  });
}
