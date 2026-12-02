import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/domain/use_cases/save_os_report_use_case.dart';
import 'package:hydra/ui/features/os_execution/view_models/os_execution_view_model.dart';

class _FakeSaveOsReportUseCase implements SaveOsReportUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStorage implements SyncQueueStorageService {
  @override
  Future<Map<String, dynamic>?> getDraft(int osId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    // saveDraft y demás escrituras: no hacen nada en estas pruebas.
    if (invocation.isMethod) return Future<void>.value();
    return super.noSuchMethod(invocation);
  }
}

/// GPS simulado: permite elegir si está encendido y qué permiso hay.
class _FakeGps extends GeolocatorPlatform {
  _FakeGps({required this.encendido, required this.permiso});

  bool encendido;
  LocationPermission permiso;

  @override
  Future<bool> isLocationServiceEnabled() async => encendido;

  @override
  Future<LocationPermission> checkPermission() async => permiso;

  @override
  Future<LocationPermission> requestPermission() async => permiso;

  @override
  Future<Position> getCurrentPosition(
          {LocationSettings? locationSettings}) async =>
      Position(
        latitude: -12.59,
        longitude: -69.18,
        timestamp: DateTime(2026, 12, 2),
        accuracy: 5,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
}

Future<OsExecutionViewModel> _crear(Future<bool> Function() activarGps) async {
  final vm = OsExecutionViewModel(
    os: const Os(id: 1),
    saveOsReportUseCase: _FakeSaveOsReportUseCase(),
    syncQueueStorageService: _FakeStorage(),
    activarGps: activarGps,
  );
  await vm.listo;
  return vm;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('con el GPS encendido no muestra el aviso de activarlo', () async {
    GeolocatorPlatform.instance =
        _FakeGps(encendido: true, permiso: LocationPermission.whileInUse);
    var avisos = 0;
    final vm = await _crear(() async {
      avisos++;
      return true;
    });

    await vm.recordLocation();

    expect(avisos, 0);
    expect(vm.latitud, -12.59);
    expect(vm.lastLocationError, isNull);
    vm.dispose();
  });

  test('con el GPS apagado pide activarlo y, si acepta, graba la ubicación',
      () async {
    final gps =
        _FakeGps(encendido: false, permiso: LocationPermission.whileInUse);
    GeolocatorPlatform.instance = gps;
    var avisos = 0;
    final vm = await _crear(() async {
      avisos++;
      gps.encendido = true;
      return true;
    });

    await vm.recordLocation();

    expect(avisos, 1);
    expect(vm.latitud, -12.59);
    expect(vm.longitud, -69.18);
    expect(vm.lastLocationError, isNull);
    vm.dispose();
  });

  test('si rechaza activar el GPS ofrece abrir los ajustes como antes',
      () async {
    GeolocatorPlatform.instance =
        _FakeGps(encendido: false, permiso: LocationPermission.whileInUse);
    final vm = await _crear(() async => false);

    await vm.recordLocation();

    expect(vm.latitud, isNull);
    expect(vm.lastLocationError, LocationError.serviceDisabled);
    expect(vm.errorMsg, contains('GPS'));
    vm.dispose();
  });
}
