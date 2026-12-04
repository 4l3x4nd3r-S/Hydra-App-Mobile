import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/domain/models/gasfitero.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/domain/models/reclamo.dart';
import 'package:hydra/ui/core/theme/app_theme.dart';
import 'package:hydra/ui/features/os_inbox/widgets/os_inbox_content.dart';

// "Ahora": 2 de diciembre de 2026, 3 PM en Perú.
final _ahora = DateTime.parse('2026-12-02T15:00:00-05:00');

Os _orden(int id, String descripcion, String fechaProgramacion,
        {String estado = 'ASIGNADO', String? fin}) =>
    Os(
      id: id,
      numeroOrden: id.toString().padLeft(7, '0'),
      estadoOrden: estado,
      fechaProgramacion: fechaProgramacion,
      fechaEjecucionFin: fin,
      reclamo:
          Reclamo(id: id, descripcion: descripcion, direccion: 'Calle $id'),
    );

final _activas = [
  _orden(1, 'Fuga de hoy', '2026-12-02T09:15:00'),
  _orden(2, 'Atoro de ayer', '2026-12-01T16:30:00'),
  _orden(3, 'Caja de hace 3 días', '2026-11-29T10:00:00'),
  _orden(4, 'Medidor de hace 30 días', '2026-11-02T10:00:00'),
];

final _archivadas = [
  _orden(10, 'Terminada hoy', '2026-12-01T08:00:00',
      estado: 'COMPLETADO', fin: '2026-12-02T11:00:00'),
  _orden(11, 'Terminada en octubre', '2026-10-01T08:00:00',
      estado: 'COMPLETADO', fin: '2026-10-05T11:00:00'),
];

Future<void> _pump(WidgetTester tester, {bool dark = false}) async {
  tester.view.physicalSize = const Size(412, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
    home: Scaffold(
      body: OsInboxContent(
        osActivas: _activas,
        osArchivadas: _archivadas,
        showOperationalDetails: false,
        now: () => _ahora,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, String texto) =>
    tester.getTopLeft(find.text(texto)).dy;

void main() {
  testWidgets('ACTIVAS se agrupa con lo atrasado primero y fechas relativas',
      (tester) async {
    await _pump(tester);

    expect(find.text('PENDIENTES DE DÍAS ANTERIORES'), findsOneWidget);
    expect(find.text('AYER'), findsOneWidget);
    expect(find.text('HOY'), findsOneWidget);

    // Orden de los grupos en pantalla.
    expect(_y(tester, 'PENDIENTES DE DÍAS ANTERIORES'),
        lessThan(_y(tester, 'AYER')));
    expect(_y(tester, 'AYER'), lessThan(_y(tester, 'HOY')));

    // Solo "Hoy" empieza desplegado; lo demás queda plegado.
    expect(find.text('Fuga de hoy'), findsOneWidget);
    expect(find.text('Caja de hace 3 días'), findsNothing);
    expect(find.text('Atoro de ayer'), findsNothing);

    // Al desplegar, la más antigua primero dentro de "días anteriores".
    await tester.tap(find.text('PENDIENTES DE DÍAS ANTERIORES'));
    await tester.pumpAndSettle();
    expect(_y(tester, 'Medidor de hace 30 días'),
        lessThan(_y(tester, 'Caja de hace 3 días')));

    await tester.tap(find.text('AYER'));
    await tester.pumpAndSettle();

    expect(find.text('Asignada: Hoy, 9:15 AM'), findsOneWidget);
    expect(find.text('Asignada: Ayer, 4:30 PM'), findsOneWidget);
    expect(find.text('Asignada: Hace 3 días'), findsOneWidget);
    expect(find.text('Asignada: Hace 30 días'), findsOneWidget);

    // Las atrasadas muestran un ícono de alerta además del color.
    expect(find.byIcon(Icons.warning_amber_rounded), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('un grupo se pliega y se despliega al tocar su encabezado',
      (tester) async {
    await _pump(tester);

    // "Pendientes de días anteriores" empieza plegado.
    expect(find.text('Medidor de hace 30 días'), findsNothing);
    expect(find.text('Fuga de hoy'), findsOneWidget);

    await tester.tap(find.text('PENDIENTES DE DÍAS ANTERIORES'));
    await tester.pumpAndSettle();
    expect(find.text('Medidor de hace 30 días'), findsOneWidget);

    await tester.tap(find.text('PENDIENTES DE DÍAS ANTERIORES'));
    await tester.pumpAndSettle();
    expect(find.text('Medidor de hace 30 días'), findsNothing);
    expect(find.text('Fuga de hoy'), findsOneWidget);
  });

  testWidgets('ARCHIVADAS muestra lo reciente abierto y los meses plegados',
      (tester) async {
    await _pump(tester);
    await tester.tap(find.text('ARCHIVADAS'));
    await tester.pumpAndSettle();

    expect(find.text('Terminada hoy'), findsOneWidget);
    expect(find.text('Terminada: Hoy, 11:00 AM'), findsOneWidget);
    expect(find.text('OCTUBRE 2026'), findsOneWidget);
    expect(find.text('Terminada en octubre'), findsNothing);

    await tester.tap(find.text('OCTUBRE 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Terminada en octubre'), findsOneWidget);
    // Las archivadas no llevan alertas de atraso.
    expect(find.text('Terminada: Hace 58 días'), findsOneWidget);
  });

  testWidgets(
      'el encabezado anuncia el grupo y su cantidad al lector de pantalla',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    expect(
      find.bySemanticsLabel('Pendientes de días anteriores, 2 órdenes'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Hoy, 1 orden'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('se ve bien en tema oscuro con texto ampliado', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, dark: true);

    expect(find.text('HOY'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('al volver a la app otro día reagrupa y recarga las órdenes',
      (tester) async {
    var ahora = _ahora;
    var recargas = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: OsInboxContent(
          osActivas: [_orden(1, 'Fuga de hoy', '2026-12-02T09:15:00')],
          osArchivadas: const [],
          now: () => ahora,
          onRefresh: () async => recargas++,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('HOY'), findsOneWidget);

    // Mismo día: no recarga.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(recargas, 0);

    // Al día siguiente: la orden pasa a "Ayer" y se piden las nuevas.
    ahora = DateTime.parse('2026-12-03T07:00:00-05:00');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(recargas, 1);
    expect(find.text('AYER'), findsOneWidget);
    // El grupo de ayer empieza plegado; se despliega para ver la orden.
    expect(find.text('Asignada: Ayer, 9:15 AM'), findsNothing);
    await tester.tap(find.text('AYER'));
    await tester.pumpAndSettle();
    expect(find.text('Asignada: Ayer, 9:15 AM'), findsOneWidget);
  });

  testWidgets(
      'el supervisor ve a quién está asignada y las órdenes sin fecha aparte',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: OsInboxContent(
          osActivas: const [
            Os(
              id: 1,
              fechaProgramacion: '2026-12-02T09:00:00',
              responsable: Gasfitero(id: 5, nombre: 'Rosa Quispe'),
            ),
            Os(id: 2, fechaProgramacion: '2026-12-02T10:00:00', cuadrillaId: 8),
            Os(id: 3, numeroOrden: '0000003'),
          ],
          osArchivadas: const [],
          now: () => _ahora,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Rosa Quispe'), findsOneWidget);
    expect(find.text('Cuadrilla 8'), findsOneWidget);
    expect(find.text('SIN FECHA'), findsOneWidget);

    // El grupo "Sin fecha" empieza plegado.
    expect(find.text('Sin fecha programada'), findsNothing);
    await tester.tap(find.text('SIN FECHA'));
    await tester.pumpAndSettle();
    expect(find.text('Sin fecha programada'), findsOneWidget);
  });
}
