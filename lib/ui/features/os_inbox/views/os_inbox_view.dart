import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/os_repository.dart';
import '../../../../domain/use_cases/start_os_use_case.dart';
import '../../../../domain/use_cases/sync_pending_reports_use_case.dart';
import '../../../core/theme/app_colors.dart';
import '../../theme_view_model.dart';
import '../../auth/views/login_view.dart';
import '../view_models/os_inbox_view_model.dart';
import '../../../../domain/models/os_tipo.dart';
import '../../os_execution/views/os_execution_view.dart';
import '../../os_detail/views/os_detail_view.dart';
import '../widgets/os_inbox_content.dart';
import '../../../core/widgets/profile_modal.dart';
import '../../catastro/views/catastro_map_view.dart';

class OsInboxView extends StatelessWidget {
  const OsInboxView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => OsInboxViewModel(
        osRepository: context.read<OsRepository>(),
        authRepository: context.read<AuthRepository>(),
        startOsUseCase: context.read<StartOsUseCase>(),
        syncPendingReportsUseCase: context.read<SyncPendingReportsUseCase>(),
      ),
      child: const _OsInboxBody(),
    );
  }
}

class _OsInboxBody extends StatefulWidget {
  const _OsInboxBody();

  @override
  State<_OsInboxBody> createState() => _OsInboxBodyState();
}

class _OsInboxBodyState extends State<_OsInboxBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _seccion = 0;

  /// El mapa se crea la primera vez que se abre Catastro y luego se conserva
  /// para no recargar los tiles al volver a Órdenes de Servicio.
  bool _catastroAbierto = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.index == _seccion) return;
    setState(() {
      _seccion = _tabController.index;
      if (_seccion == 1) _catastroAbierto = true;
    });
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final themeVm = context.watch<ThemeViewModel>();
    final vm = context.watch<OsInboxViewModel>();

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 48,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: c.primary.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.water_drop_rounded,
              color: themeVm.isLight ? c.primary : c.onSurface,
              size: 24,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HYDRA',
                style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: c.onSurface)),
            Text('Sistema de Gestión Operativa',
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: c.onSurfaceVariant)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: PopupMenuButton<String>(
              offset: const Offset(0, 56),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              color: c.surface,
              elevation: 4,
              icon: CircleAvatar(
                radius: 18,
                backgroundColor: c.onSurface.withValues(alpha: 0.12),
                child: Text(
                  vm.userName.isNotEmpty ? vm.userName[0].toUpperCase() : 'U',
                  style: TextStyle(
                    color: c.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              onSelected: (value) async {
                switch (value) {
                  case 'profile':
                    ProfileModal.show(
                      context,
                      userName: vm.userName,
                      role: vm.userRole,
                      cuadrilla: vm.cuadrillaNombre,
                      area: vm.areaVisible,
                    );
                    break;
                  case 'theme':
                    themeVm.toggle();
                    break;
                  case 'logout':
                    if (vm.pendingSyncOrders.isNotEmpty) {
                      if (!context.mounted) break;
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Sincronización Pendiente'),
                          content: const Text(
                              'No puedes cerrar sesión porque tienes reportes sin sincronizar. Por favor, conéctate a internet y espera a que se envíen antes de salir.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Entendido'),
                            ),
                          ],
                        ),
                      );
                      break;
                    }
                    final authRepo = context.read<AuthRepository>();
                    await authRepo.logout();
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginView()),
                      );
                    }
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vm.userName.isNotEmpty ? vm.userName : 'Usuario',
                          style: TextStyle(
                              color: c.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      Text(vm.userRole,
                          style: TextStyle(
                              color: c.onSurfaceVariant, fontSize: 12)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.account_circle_outlined,
                          color: c.onSurfaceVariant, size: 20),
                      const SizedBox(width: 12),
                      Text('Ver Perfil', style: TextStyle(color: c.onSurface)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'theme',
                  child: Row(
                    children: [
                      Icon(
                        themeVm.isLight
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: c.onSurfaceVariant,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(themeVm.isLight ? 'Modo Oscuro' : 'Modo Claro',
                          style: TextStyle(color: c.onSurface)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded,
                          color: Color(0xFFDC2626), size: 20),
                      SizedBox(width: 12),
                      Text('Cerrar Sesión',
                          style: TextStyle(color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: c.border.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                // El efecto al pulsar sigue la forma redondeada de la barra.
                splashBorderRadius: BorderRadius.circular(24),
                indicator: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: c.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                labelColor: c.onPrimary,
                unselectedLabelColor: c.onSurfaceVariant,
                labelStyle: const TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 0.3,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.assignment_outlined, size: 18),
                        const SizedBox(width: 8),
                        // O.T. para las cuadrillas de Distribución.
                        Text(vm.siglaOrdenes),
                      ],
                    ),
                  ),
                  const Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Catastro'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _seccion,
        children: [
          OsInboxContent(
            showOperationalDetails: false,
            siglaOrdenes: vm.siglaOrdenes,
            osActivas: vm.osActivas,
            osArchivadas: vm.osArchivadas,
            isLoading: vm.recargandoOs,
            errorMessage: vm.syncErrorMessage,
            pendingSyncCount: vm.pendingSyncCount,
            pendingSyncOrders: vm.pendingSyncOrders,
            isSyncing: vm.sincronizandoManual,
            onSync: vm.syncManual,
            onRefresh: vm.refreshOs,
            isLiderOfOs: vm.canExecuteOs,
            onTapActiva: (os) {
              final isLider = vm.canExecuteOs(os);

              if (isLider && os.estadoOrden != 'ASIGNADO') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OsExecutionView(os: os),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OsDetailView(
                    os: os,
                    showReadOnlyBanner: !isLider,
                    isGasfiteroView: true,
                    onRegistrarSolucion: isLider
                        ? () async {
                            try {
                              if (os.estadoOrden == 'ASIGNADO') {
                                await vm.startOs(os);
                              }
                            } catch (e) {
                              debugPrint('Error starting OS: $e');
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'No se pudo iniciar la ${os.siglaTipo} Inténtelo nuevamente.',
                                    ),
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                              }
                              return;
                            }

                            // We fetch the updated OS from the ViewModel so it has the new "EN_PROCESO" status and Start Date
                            final updatedOs = vm.osActivas.firstWhere(
                                (o) => o.id == os.id,
                                orElse: () => os);

                            if (context.mounted) {
                              // Navegamos al formulario de ejecución (Solución)
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      OsExecutionView(os: updatedOs),
                                ),
                              );
                            }
                          }
                        : null,
                  ),
                ),
              );
            },
            onTapArchivada: (os) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      OsDetailView(os: os, isGasfiteroView: true),
                ),
              );
            },
          ),
          _catastroAbierto ? const CatastroMapView() : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
