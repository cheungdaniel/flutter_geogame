import 'dart:io';

import 'package:flutter_geogame/config/map_camera.dart';
import 'package:flutter_geogame/data/mock_route_loader.dart';
import 'package:flutter_geogame/models/cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initial camera is Central, Hong Kong', () {
    expect(kInitialCameraPosition.latitude, 22.2819);
    expect(kInitialCameraPosition.longitude, 114.1581);
    expect(kInitialCameraPosition.zoom, 14.5);
  });

  test('Hong Kong mock route parses into caches', () {
    final raw = File('assets/mock/hk_island_route.json').readAsStringSync();
    final List<Cache> caches = cachesFromMockJson(raw);

    expect(caches.length, 9);
    expect(
        caches
            .where((cache) => cache.visible && cache.schowFor == 'all')
            .length,
        3);
    expect(caches.where((cache) => cache.isFinal).single.code, 'peak');
    expect(caches.map((cache) => cache.code).toSet().length, caches.length);

    for (final cache in caches) {
      expect(cache.coordinates.latitude, greaterThanOrEqualTo(22.24));
      expect(cache.coordinates.latitude, lessThanOrEqualTo(22.30));
      expect(cache.coordinates.longitude, greaterThanOrEqualTo(114.14));
      expect(cache.coordinates.longitude, lessThanOrEqualTo(114.18));
    }
  });
}
