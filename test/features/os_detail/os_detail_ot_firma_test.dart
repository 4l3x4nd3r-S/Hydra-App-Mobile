import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/models/os_dto.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/ui/core/theme/app_theme.dart';
import 'package:hydra/ui/features/os_detail/views/os_detail_view.dart';

const _ot = Os(
  id: 9,
  tipoOrden: 'OT',
  numeroOrden: '0000001',
  estadoOrden: 'ASIGNADO',
  instalacionAgua: true,
  trabajoAEjecutar: 'Instalación',
  ubicacion: 'Jr. Loreto',
  propietario: 'Juan',
  firmaSupervisorUrl: 'https://example.test/evidencias/9/firma/sup.png',
  supervisorNombre: 'MARIO RAMIREZ CHIPA',
);

void main() {
  test('la O.T. con firmas se lee del JSON del servidor', () {
    final dto = OsDto.fromJson({
      'id': 9,
      'tipo_orden': 'OT',
      'instalacion_agua': true,
      'instalacion_desague': false,
      'latitud': null,
      'longitud': null,
      'firma_supervisor_url': 'https://x/firma/s.png',
      'firma_usuario_url': null,
    });
    expect(dto.instalacionAgua, isTrue);
    expect(dto.copyWith(latitud: 1.5).instalacionDesague, isFalse);
    expect(_ot.copyWith(latitud: 1.0).instalacionAgua, isTrue);
  });

  testWidgets('muestra la firma del supervisor dentro del pliegue de la O.T.',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: const OsDetailView(os: _ot, isGasfiteroView: true),
    ));
    await tester.tap(find.text('Información de la orden de trabajo'));
    await tester.pump(const Duration(milliseconds: 500));
    // Antes fallaba: "type 'bool' is not a subtype of type 'double?'".
    expect(tester.takeException(), isNull);
    expect(find.text('FIRMA DEL SUPERVISOR DEL ÁREA DE DISTRIBUCIÓN'),
        findsOneWidget);
  });
}
