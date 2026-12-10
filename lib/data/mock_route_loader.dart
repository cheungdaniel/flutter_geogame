import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_geogame/models/cache.dart';

class MockRouteLoader {
  static const String assetPath = 'assets/mock/hk_island_route.json';

  static Future<List<Cache>> loadHongKongRoute() async {
    final raw = await rootBundle.loadString(assetPath);
    return cachesFromMockJson(raw);
  }
}

List<Cache> cachesFromMockJson(String raw) {
  final decoded = jsonDecode(raw);
  final List<dynamic> rows;
  if (decoded is List) {
    rows = decoded;
  } else if (decoded is Map && decoded['caches'] is List) {
    rows = decoded['caches'] as List<dynamic>;
  } else {
    throw const FormatException(
        'Mock route JSON must be a list or an object with caches');
  }

  return rows.map((row) {
    final item = Map<String, dynamic>.from(row as Map);
    return Cache(
      id: _asString(item['id']),
      icon: _asString(item['icon']),
      description: _asString(item['description']),
      header: _asString(item['header']),
      visible: item['visible'] == true,
      found: item['found'] == true,
      foundBy: _asString(item['found_by']),
      schowFor: _asString(item['schow_for']),
      code: _asString(item['code']).trim().toLowerCase(),
      isFinal: item['is_final'] == true,
      coordinates:
          GeoPoint(_asDouble(item['latitude']), _asDouble(item['longitude'])),
    );
  }).toList();
}

String _asString(dynamic value) {
  if (value == null) {
    return '';
  }
  return value.toString();
}

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.parse(value.toString());
}
