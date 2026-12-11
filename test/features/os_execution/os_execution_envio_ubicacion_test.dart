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
  final List<List<dynamic>> envios = [];

  @override
  Future<void> sendLocation(
    int osId,
    double lat,
    double lon,
    String capturadaEn,
  ) async {
    envios.add([osId, lat, lon, capturadaEn]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<OsExecutionViewModel> _crear(_FakeRepo repo) async {
  final vm = OsExecutionViewModel(
    os: const Os(id: 7),
    saveOsReportUseCase: _FakeSaveReport(),
    syncQueueStorageService: _FakeStorage(),
    osRepository: repo,
  );
  await vm.listo;
  return vm;
}

void main() {
  test('confirmar el Paso 1 envía la ubicación con su hora', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    vm.latitud = -12.58688;
    vm.longitud = -69.19350;
    vm.ubicacionCapturadaEn = '2026-12-04T16:46:39.000Z';

    expect(vm.confirmarPaso(0), isTrue);
    await Future<void>.delayed(Duration.zero);

    expect(repo.envios, [
      [7, -12.58688, -69.19350, '2026-12-04T16:46:39.000Z']
    ]);
    vm.dispose();
  });

  test('sin ubicación no se confirma ni se envía nada', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);

    expect(vm.confirmarPaso(0), isFalse);
    await Future<void>.delayed(Duration.zero);

    expect(repo.envios, isEmpty);
    vm.dispose();
  });

  test('si el punto no tiene hora guardada se usa la de la confirmación',
      () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    vm.latitud = -12.5;
    vm.longitud = -69.1;

    expect(vm.confirmarPaso(0), isTrue);
    await Future<void>.delayed(Duration.zero);

    expect(repo.envios.single[3], isNotEmpty);
    expect(DateTime.tryParse(repo.envios.single[3] as String), isNotNull);
    vm.dispose();
  });

  test('registrar de nuevo y confirmar manda el punto nuevo', () async {
    final repo = _FakeRepo();
    final vm = await _crear(repo);
    vm.latitud = -12.5;
    vm.longitud = -69.1;
    vm.ubicacionCapturadaEn = '2026-12-04T16:40:00.000Z';
    vm.confirmarPaso(0);
    await Future<void>.delayed(Duration.zero);

    vm.latitud = -12.6;
    vm.longitud = -69.2;
    vm.ubicacionCapturadaEn = '2026-12-04T16:46:39.000Z';
    vm.confirmarPaso(0);
    await Future<void>.delayed(Duration.zero);

    expect(repo.envios.last, [7, -12.6, -69.2, '2026-12-04T16:46:39.000Z']);
    vm.dispose();
  });
}
