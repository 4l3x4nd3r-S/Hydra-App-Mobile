import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../data/services/app_environment.dart';

/// Mapa base del apartado Catastro del técnico.
///
/// Por ahora solo muestra el mapa del ámbito de trabajo. Las capas
/// (válvulas, sectores, puntos de presión) y sus acciones se agregarán en
/// siguientes iteraciones.
class CatastroMapView extends StatefulWidget {
  const CatastroMapView({
    super.key,
    this.tileProvider,
    this.initialCenter,
    this.initialZoom = 14,
  });

  /// Permite inyectar tiles de prueba; en producción se usan los del entorno.
  final TileProvider? tileProvider;

  /// Centro inicial; si se omite se usa el del entorno.
  final LatLng? initialCenter;

  final double initialZoom;

  @override
  State<CatastroMapView> createState() => _CatastroMapViewState();
}

class _CatastroMapViewState extends State<CatastroMapView> {
  final MapController _controller = MapController();

  late final LatLng _center = widget.initialCenter ??
      LatLng(
        double.parse(AppEnvironment.mapCenterLatitude),
        double.parse(AppEnvironment.mapCenterLongitude),
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCenter: _center,
        initialZoom: widget.initialZoom,
        minZoom: 3,
        maxZoom: 22,
        backgroundColor: const Color(0xFFE8ECEF),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: AppEnvironment.mapTileUrl,
          subdomains: const ['a', 'b', 'c', 'd'],
          userAgentPackageName: 'com.hydra.app',
          maxNativeZoom: 20,
          tileProvider: widget.tileProvider,
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: IgnorePointer(
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '© OpenStreetMap contributors, © CARTO',
                style: TextStyle(color: Color(0xFF334155), fontSize: 10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
