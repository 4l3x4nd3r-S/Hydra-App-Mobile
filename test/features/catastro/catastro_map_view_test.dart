import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/ui/core/theme/app_theme.dart';
import 'package:hydra/ui/features/catastro/views/catastro_map_view.dart';
import 'package:latlong2/latlong.dart';

class _TestTiles extends TileProvider {
  final _pixel = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABpfZFQAAAAABJRU5ErkJggg==');

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_pixel);
}

const _centro = LatLng(-12.5933, -69.1883);

void main() {
  testWidgets('muestra el mapa base centrado en el ámbito de trabajo',
      (tester) async {
    tester.view.physicalSize = const Size(412, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: CatastroMapView(
          initialCenter: _centro,
          tileProvider: _TestTiles(),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final mapa = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(mapa.options.initialCenter, _centro);
    expect(mapa.options.initialZoom, 14);

    final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(tiles.tileProvider, isA<_TestTiles>());

    expect(
      find.text('© OpenStreetMap contributors, © CARTO'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
