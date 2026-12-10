import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_geogame/game/play_session.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlayController extends ChangeNotifier {
  PlayController({Random? random, PlaySession? session})
      : _random = random ?? Random(),
        session = session ?? PlaySession();

  final Random _random;
  PlaySession session;
  final PhotoBin photos = PhotoBin();
  bool ready = false;
  double? latitude;
  double? longitude;

  static const String _key = 'hk_tram_hunt_v2';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          session = PlaySession.fromJson(Map<String, dynamic>.from(decoded));
        }
      }
    } catch (error) {
      debugPrint('Session load failed: $error');
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(session.toJson()));
    } catch (error) {
      debugPrint('Session save failed: $error');
    }
  }

  Future<void> setProfile(String name, String school) async {
    session.playerName = name.trim();
    session.school = school.trim();
    await _save();
  }

  Future<void> joinTeam(int number) async {
    session.teamNumber = number;
    await _save();
  }

  int rollTeam() => _random.nextInt(6) + 1;

  Future<void> setCaptain(bool value) async {
    session.isCaptain = value;
    if (value) {
      session.roleId = 'leader';
    }
    await _save();
  }

  Future<void> setRole(String roleId) async {
    session.roleId = roleId;
    await _save();
  }

  Future<void> setTester({bool? arrive, bool? board}) async {
    if (arrive != null) {
      session.testerArrive = arrive;
    }
    if (board != null) {
      session.previewBoard = board;
    }
    await _save();
  }

  void onLocation(double lat, double lon) {
    latitude = lat;
    longitude = lon;
    notifyListeners();
  }

  Future<void> addGroupPhoto(int order, Uint8List bytes) async {
    photos.put('group-$order', bytes);
    final work = session.work(order);
    work.groupPhoto = true;
    work.raised = stopByOrder(order).secretCandidate && session.secretReleased;
    await _save();
  }

  Future<void> addMissionPhoto(int order, Uint8List bytes) async {
    photos.put('mission-$order', bytes);
    session.work(order).photo = true;
    await _save();
  }

  Future<void> setResearch(int order, String answer) async {
    final work = session.work(order);
    work.researchAnswer = answer;
    work.research = researchMatches(stopByOrder(order), answer);
    await _save();
  }

  Future<void> setPr(int order,
      {required String notes, required bool filmed}) async {
    final work = session.work(order);
    work.prNotes = notes;
    work.prFilm = filmed && notes.trim().isNotEmpty;
    await _save();
  }

  Future<void> setFinance(int order, String note) async {
    session.work(order).financeNote = note;
    await _save();
  }

  Future<void> setCancelled(int order, bool value) async {
    session.work(order).cancelled = value;
    await _save();
  }

  Future<void> completeStop(int order) async {
    if (!session.completedOrders.contains(order)) {
      session.completedOrders = List<int>.from(session.completedOrders)
        ..add(order);
    }
    session.currentOrder = order;
    await _save();
  }

  DiceLanding rollDice(int fromOrder) {
    final face = _random.nextInt(6) + 1;
    return landFromDice(fromOrder, face);
  }

  Future<void> chooseStop(int order) async {
    session.currentOrder = order;
    await _save();
  }

  Future<void> submitPresentation(
      {required int themes, required bool interviews}) async {
    session.presentationThemes = themes;
    session.presentationInterviews = interviews;
    session.presentationSubmitted = true;
    await _save();
  }

  Future<void> playAgain() async {
    session = PlaySession();
    photos.clear();
    latitude = null;
    longitude = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (error) {
      debugPrint('Session clear failed: $error');
    }
    notifyListeners();
  }

  bool boardVisible(DateTime now) =>
      leaderboardOpen(now, preview: session.previewBoard);

  List<BoardRow> boardRows() {
    final team = session.teamNumber ?? 5;
    return buildBoard(team, session.totalScore);
  }
}
