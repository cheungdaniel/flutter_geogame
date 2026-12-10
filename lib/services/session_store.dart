import 'dart:convert';

import 'package:flutter_geogame/models/game_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SessionStore {
  Future<GameSession?> load();

  Future<void> save(GameSession session);

  Future<void> clear();
}

class MemorySessionStore implements SessionStore {
  GameSession? session;

  @override
  Future<void> clear() async {
    session = null;
  }

  @override
  Future<GameSession?> load() async => session;

  @override
  Future<void> save(GameSession value) async {
    session = GameSession.fromJson(value.toJson());
  }
}

class PrefsSessionStore implements SessionStore {
  static const String _key = 'hk_city_hunt_session_v1';

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  @override
  Future<GameSession?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return GameSession.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(GameSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(session.toJson()));
  }
}
