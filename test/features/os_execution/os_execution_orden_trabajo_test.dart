import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/services/sync_queue_storage_service.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/domain/models/os_tipo.dart';
import 'package:hydra/domain/use_cases/save_os_report_use_case.dart';
import 'package:hydra/ui/features/os_execution/view_models/os_execution_view_model.dart';

class _FakeSaveOsReportUseCase implements SaveOsReportUseCase {
  String? fotosSolucionEnviadas;
  String? codigoMedidorEnviado;
  Exception? falla;

  @override
  Future<void> call({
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
    fotosSolucionEnviadas = fotosSolucionUrls;
    codigoMedidorEnviado = codigoMedidorNuevo;
    if (falla case final error?) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncQueueStorageService implements SyncQueueStorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Map<String, dynamic>?> getDraft(int osId) async => null;

  final borradoresBorrados = <int>[];

  @override
  Future<void> deleteDraft(int osId) async => borradoresBorrados.add(osId);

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
}

const _ot = Os(
  id: 77,
  tipoOrden: 'OT',
  numeroOrden: '0000001',
  instalacionAgua: true,
  otroTrabajo: 'Cambio de caja',
  trabajoAEjecutar: 'Instalación de conexión domiciliaria',
  ubicacion: 'Jr. Loreto 123',
  propietario: 'Juan Perez',
  latitud: -12.59,
  longitud: -69.18,
);

final _firma = Uint8List.fromList([137, 80, 78, 71, 1, 2, 3]);

void main() {
  late Directory carpeta;

  setUp(() async {
    carpeta = await Directory.systemTemp.createTemp('hydra_firma_test');
  });

  tearDown(() async {
    if (carpeta.existsSync()) await carpeta.delete(recursive: true);
  });

  Future<OsExecutionViewModel> crear(Os os,
      {_FakeSaveOsReportUseCase? save,
      _FakeSyncQueueStorageService? cola}) async {
    final vm = OsExecutionViewModel(
      os: os,
      saveOsReportUseCase: save ?? _FakeSaveOsReportUseCase(),
      syncQueueStorageService: cola ?? _FakeSyncQueueStorageService(),
      directorioFirma: () async => carpeta,
    );
    await vm.listo;
    return vm;
  }

  /// Confirma los pasos 0 a 3 y registra la hora de finalización.
  void completarHastaCierre(OsExecutionViewModel vm) {
    vm.confirmarPaso(0);
    vm.agregarFotoProblema('/tmp/p.jpg');
    vm.confirmarPaso(1);
    vm.agregarFotoSolucion('/tmp/s.jpg');
    vm.confirmarPaso(2);
    vm.trabajoEjecutadoController.text = 'Conexión instalada';
    vm.confirmarPaso(3);
    vm.updateFechaInicio(DateTime.now().subtract(const Duration(hours: 2)));
    vm.updateFechaFin(vm.fechaInicio!.add(const Duration(hours: 1)));
  }

  test('un cierre sin conexión avisa que quedó pendiente de envío', () async {
    final save = _FakeSaveOsReportUseCase()
      ..falla = const CierrePendienteException();
    final cola = _FakeSyncQueueStorageService();
    final vm = await crear(_ot, save: save, cola: cola);
    vm.numeroMedidorController.text = 'MED-1234';
    completarHastaCierre(vm);
    await vm.guardarFirma(_firma);

    expect(await vm.submit(), isTrue);
    expect(vm.errorMsg, contains('pendiente de envío'));
    expect(vm.isSubmitting, isFalse);
    // Ya está en la cola: no debe quedar además como borrador.
    expect(cola.borradoresBorrados, [_ot.id]);
    vm.dispose();
  });

  test('no envía un borrador con hora de finalización futura', () async {
    final vm = await crear(_ot);
    completarHastaCierre(vm);
    await vm.guardarFirma(_firma);
    vm.fechaFin = DateTime.now().add(const Duration(hours: 1));

    expect(await vm.submit(), isFalse);
    expect(vm.errorMsg, contains('posterior a la hora actual'));
    vm.dispose();
  });

  group('Datos de la O.T.', () {
    test('muestra el número de medidor que ya trae la O.T.', () async {
      final vm = await crear(_ot.copyWith(codigoMedidorNuevo: 'MED-999'));
      expect(vm.numeroMedidorController.text, 'MED-999');
      vm.dispose();
    });

    test('el técnico registra el número de medidor y viaja al cierre',
        () async {
      final save = _FakeSaveOsReportUseCase();
      final vm = await crear(_ot, save: save);
      vm.numeroMedidorController.text = '  MED-1234  ';
      completarHastaCierre(vm);
      await vm.guardarFirma(_firma);

      expect(await vm.submit(), isTrue);
      expect(save.codigoMedidorEnviado, 'MED-1234');
      vm.dispose();
    });

    test('identifica la O.T. y arma sus textos', () {
      expect(_ot.esOt, isTrue);
      expect(_ot.siglaTipo, 'O.T.');
      expect(_ot.tiposTrabajo, 'Inst. agua · Cambio de caja');
      expect(_ot.descripcionVisible, 'Instalación de conexión domiciliaria');
      expect(_ot.direccionVisible, 'Jr. Loreto 123');
      expect(_ot.tieneFirmaSupervisor, isFalse);
      expect(const Os(id: 1).esOt, isFalse);
      expect(const Os(id: 1).siglaTipo, 'O.S.');
    });
  });

  group('Firma del jefe de cuadrilla', () {
    test('en la O.T. es obligatoria para finalizar', () async {
      final vm = await crear(_ot);
      completarHastaCierre(vm);

      expect(vm.firmaObligatoria, isTrue);
      expect(vm.puedeFinalizar, isFalse);
      expect(vm.mensajePendiente, 'Registre la firma del jefe de cuadrilla.');

      await vm.guardarFirma(_firma);
      expect(vm.puedeFinalizar, isTrue);
      vm.dispose();
    });

    test('en la O.S. sigue siendo opcional', () async {
      final vm = await crear(_ot.copyWith(tipoOrden: 'OS'));
      completarHastaCierre(vm);

      expect(vm.firmaObligatoria, isFalse);
      expect(vm.puedeFinalizar, isTrue);
      vm.dispose();
    });

    test('se conserva si la pantalla se vuelve a abrir', () async {
      final primera = await crear(_ot);
      await primera.guardarFirma(_firma);
      primera.dispose();

      final segunda = await crear(_ot);
      expect(segunda.userSignature, _firma);

      await segunda.eliminarFirma();
      expect(segunda.userSignature, isNull);
      expect(File('${carpeta.path}/signature_77.png').existsSync(), isFalse);
      segunda.dispose();
    });

    test('viaja con las fotos de la solución al finalizar', () async {
      final save = _FakeSaveOsReportUseCase();
      final vm = await crear(_ot, save: save);
      completarHastaCierre(vm);
      await vm.guardarFirma(_firma);

      expect(await vm.submit(), isTrue);
      expect(save.fotosSolucionEnviadas,
          '/tmp/s.jpg,${carpeta.path}/signature_77.png');
      vm.dispose();
    });

    test('la conformidad del usuario es opcional y viaja aparte', () async {
      final save = _FakeSaveOsReportUseCase();
      final vm = await crear(_ot, save: save);
      completarHastaCierre(vm);
      await vm.guardarFirma(_firma);
      // Sin conformidad igual se puede finalizar.
      expect(vm.puedeFinalizar, isTrue);

      await vm.guardarFirmaConformidad(_firma);
      expect(await vm.submit(), isTrue);
      expect(
          save.fotosSolucionEnviadas,
          '/tmp/s.jpg,${carpeta.path}/signature_77.png,'
          '${carpeta.path}/conformidad_77.png');
      vm.dispose();
    });
  });
}
