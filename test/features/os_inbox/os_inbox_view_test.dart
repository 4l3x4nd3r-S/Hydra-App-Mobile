import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/data/repositories/auth_repository.dart';
import 'package:hydra/data/repositories/os_repository.dart';
import 'package:hydra/data/repositories/theme_repository.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/domain/models/pending_sync_report.dart';
import 'package:hydra/domain/use_cases/start_os_use_case.dart';
import 'package:hydra/domain/use_cases/sync_pending_reports_use_case.dart';
import 'package:hydra/ui/core/theme/app_theme.dart';
import 'package:hydra/ui/features/os_inbox/views/os_inbox_view.dart';
import 'package:hydra/ui/features/theme_view_model.dart';
import 'package:provider/provider.dart';

class _FakeOsRepository implements OsRepository {
  final _controller = StreamController<void>.broadcast();

  @override
  Stream<void> get syncStream => _controller.stream;

  @override
  Future<List<Os>> getAssignedOrders() async => const [];

  @override
  Future<List<PendingSyncReport>> getPendingReports() async => const [];

  Future<void> close() => _controller.close();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<String?> getUserName() async => 'Técnico';

  @override
  Future<String?> getUserRole() async => 'GASFITERO';

  @override
  Future<String?> getUserCode() async => 'G-01';

  @override
  Future<int?> getUserId() async => 10;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStartOsUseCase implements StartOsUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncPendingReportsUseCase implements SyncPendingReportsUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeThemeRepository implements ThemeRepository {
  @override
  Future<ThemeMode> loadThemeMode() async => ThemeMode.light;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('el técnico ve los apartados O.S. y Catastro', (tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final osRepository = _FakeOsRepository();
    addTearDown(osRepository.close);
    final themeViewModel =
        ThemeViewModel(themeRepository: _FakeThemeRepository());

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<OsRepository>.value(value: osRepository),
        Provider<AuthRepository>.value(value: _FakeAuthRepository()),
        Provider<StartOsUseCase>.value(value: _FakeStartOsUseCase()),
        Provider<SyncPendingReportsUseCase>.value(
            value: _FakeSyncPendingReportsUseCase()),
        ChangeNotifierProvider<ThemeViewModel>.value(value: themeViewModel),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const OsInboxView(),
      ),
    ));
    await tester.pumpAndSettle();

    final tabBar = find.byType(TabBar);
    expect(
      find.descendant(of: tabBar, matching: find.text('O.S.')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tabBar, matching: find.text('Catastro')),
      findsOneWidget,
    );

    // El efecto al pulsar es redondeado, como la barra.
    expect(tester.widget<TabBar>(tabBar).splashBorderRadius,
        BorderRadius.circular(24));

    // La bandeja de órdenes se conserva como primer apartado.
    expect(find.text('ACTIVAS'), findsOneWidget);
    expect(find.text('ARCHIVADAS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
