import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_geogame/models/stage.dart';

class RouteRepository {
  static const String assetPath = 'assets/routes/hk_island_city_hunt_demo.json';

  const RouteRepository();

  Future<HuntRoute> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return parseRoute(raw);
  }
}

HuntRoute parseRoute(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('Route JSON must be an object');
  }
  return HuntRoute.fromJson(Map<String, dynamic>.from(decoded));
}
