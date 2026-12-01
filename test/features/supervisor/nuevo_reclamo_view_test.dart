import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/repositories/catalog_repository.dart';
import 'package:hydra/data/repositories/supervisor_repository.dart';
import 'package:hydra/domain/models/reclamo.dart';
import 'package:hydra/domain/use_cases/crear_reclamo_use_case.dart';
import 'package:hydra/ui/core/theme/app_theme.dart';
import 'package:hydra/ui/features/supervisor/view_models/nuevo_reclamo_view_model.dart';
import 'package:hydra/ui/features/supervisor/views/nuevo_reclamo_view.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_catalog_repository.dart';

class _FakeSupervisorRepository implements SupervisorRepository {
  Reclamo? creado;

  @override
  Future<Reclamo> crearReclamo(Reclamo borrador) async {
    creado = borrador;
    return borrador;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Abre NuevoReclamoView sobre una pantalla inicial, como en la app,
/// y guarda en [resultado] lo que devuelva al cerrarse.
Future<_FakeSupervisorRepository> _abrirFormulario(
  WidgetTester tester,
  ValueNotifier<Object?> resultado,
) async {
  // Ancho amplio: la fuente de pruebas (Ahem) es más ancha que la real.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repo = _FakeSupervisorRepository();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<CrearReclamoUseCase>(
            create: (_) => CrearReclamoUseCase(repository: repo)),
        Provider<CatalogRepository>(create: (_) => FakeCatalogRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultado.value = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NuevoReclamoView()),
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return repo;
}

NuevoReclamoViewModel _viewModel(WidgetTester tester) {
  final context = tester.element(find.text('Guardar'));
  return Provider.of<NuevoReclamoViewModel>(context, listen: false);
}

Future<void> _tocarGuardar(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar'));
  await tester.tap(find.text('Guardar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('con campos vacíos avisa que hay errores y no se cierra',
      (tester) async {
    final resultado = ValueNotifier<Object?>(null);
    final repo = await _abrirFormulario(tester, resultado);

    await _tocarGuardar(tester);

    expect(find.text('Por favor, corrija los errores marcados en rojo'),
        findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(repo.creado, isNull);
    expect(resultado.value, isNull);
  });

  testWidgets('con datos válidos crea el reclamo y cierra devolviendo true',
      (tester) async {
    final resultado = ValueNotifier<Object?>(null);
    final repo = await _abrirFormulario(tester, resultado);

    final vm = _viewModel(tester);
    vm.codigoController.text = '12345';
    vm.numeroSuministroController.text = '004444';
    vm.descripcionController.text = 'Fuga visible';
    vm.nombreController.text = 'Usuario Prueba';
    vm.direccionController.text = 'Avenida Principal';
    vm.telefonoController.text = '987654321';
    vm.emailController.text = 'usuario@prueba.com';

    await _tocarGuardar(tester);

    expect(repo.creado?.numeroSuministro, '004444');
    expect(find.text('Reclamo creado exitosamente'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
    expect(resultado.value, isTrue);
  });
}
