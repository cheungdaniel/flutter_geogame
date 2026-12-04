import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_geogame/models/cache.dart';

class MockRouteLoader {
  static const String assetPath = 'assets/mock/hk_island_route.json';

  static Future<List<Cache>> loadHongKongRoute() async {
    String raw = await rootBundle.loadString(assetPath);
    return cachesFromMockJson(raw);
  }
}

List<Cache> cachesFromMockJson(String raw) {
  dynamic decoded = jsonDecode(raw);
  List<dynamic> rows;
  if (decoded is List) {
    rows = decoded;
  } else if (decoded is Map && decoded['caches'] is List) {
    rows = decoded['caches'];
  } else {
    throw FormatException(
        'Mock route JSON must be a list or an object with caches');
  }

  List<Cache> caches = new List<Cache>();
  for (var row in rows) {
    Map<String, dynamic> item = Map<String, dynamic>.from(row);
    caches.add(new Cache(
      _asString(item['id']),
      _asString(item['icon']),
      _asString(item['description']),
      _asString(item['header']),
      _asBool(item['visible']),
      _asBool(item['found']),
      _asString(item['found_by']),
      _asString(item['schow_for']),
      _asString(item['code']).trim().toLowerCase(),
      _asBool(item['is_final']),
      new GeoPoint(_asDouble(item['latitude']), _asDouble(item['longitude'])),
    ));
  }
  return caches;
}

String _asString(dynamic value) {
  if (value == null) {
    return '';
  }
  return value.toString();
}

bool _asBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  return false;
}

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.parse(value.toString());
}
