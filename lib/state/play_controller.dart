import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/play_session.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlayController extends ChangeNotifier {
  PlayController({Random? random, PlaySession? session, EventState? event})
      : _random = random ?? Random(),
        session = session ?? PlaySession(),
        event = event ?? EventState();

  final Random _random;
  PlaySession session;
  EventState event;
  final PhotoBin photos = PhotoBin();
  bool ready = false;
  bool organiserUnlocked = false;
  double? latitude;
  double? longitude;

  static const String _key = 'hk_tram_hunt_v2';
  static const String _eventKey = 'hk_tram_event_v1';

  bool get huntActionsOpen => event.running;

  Future<void> load() async {
    var eventMissing = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          session = PlaySession.fromJson(Map<String, dynamic>.from(decoded));
        }
      }
      final eventRaw = prefs.getString(_eventKey);
      if (eventRaw != null && eventRaw.isNotEmpty) {
        final decoded = jsonDecode(eventRaw);
        if (decoded is Map) {
          event = EventState.fromJson(Map<String, dynamic>.from(decoded));
          eventMissing = false;
        }
      }
    } catch (error) {
      debugPrint('Session load failed: $error');
    }
    if (eventMissing) {
      _seedEventFromSession();
    }
    _cachePhotos();
    _applyUnlocks();
    ready = true;
    notifyListeners();
  }

  Future<void> _save({bool includeEvent = false}) async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(session.toJson()));
      if (includeEvent) {
        await prefs.setString(_eventKey, jsonEncode(event.toJson()));
      }
    } catch (error) {
      debugPrint('Session save failed: $error');
    }
  }

  void _seedEventFromSession() {
    final team = session.teamNumber;
    if (team == null) {
      return;
    }
    for (final entry in session.stops.entries) {
      if (!entry.value.groupPhoto) {
        continue;
      }
      final station = event.team(team).station(entry.key);
      station.status = PhotoCheck.correct;
      station.raised = entry.value.raised;
      if (entry.value.raised) {
        station.secretShot = true;
      }
    }
  }

  void _cachePhotos() {
    for (final entry in event.organiserPhotos.entries) {
      photos.put('organiser-${entry.key}', entry.value);
    }
    final team = session.teamNumber;
    if (team == null) {
      return;
    }
    for (final entry in event.team(team).stations.entries) {
      final bytes = entry.value.photo;
      if (bytes != null && bytes.isNotEmpty) {
        photos.put('group-${entry.key}', bytes);
      }
    }
  }

  void _applyUnlocks() {
    final team = session.teamNumber;
    if (team == null) {
      return;
    }
    for (final stop in kTramStops) {
      final check = event.team(team).station(stop.order);
      final work = session.work(stop.order);
      final unlocked = check.status == PhotoCheck.correct;
      work.groupPhoto = unlocked;
      work.raised = unlocked && check.raised && event.isSecret(stop.order);
      work.cancelled = event.cancelledFor(team, stop.order);
    }
  }

  void _promoteSecretShots() {
    final team = session.teamNumber;
    if (team == null || !session.secretReleased) {
      return;
    }
    for (final stop in kTramStops) {
      if (!event.isSecret(stop.order)) {
        continue;
      }
      final station = event.team(team).station(stop.order);
      if (station.status == PhotoCheck.correct &&
          station.raised &&
          !station.secretOptOut) {
        station.secretShot = true;
      }
    }
  }

  bool tryUnlock(String code) {
    if (!organiserCodeOk(code)) {
      return false;
    }
    organiserUnlocked = true;
    notifyListeners();
    return true;
  }

  PhotoCheck photoStatus(int order) {
    final team = session.teamNumber;
    if (team == null) {
      return PhotoCheck.none;
    }
    return event.team(team).station(order).status;
  }

  int teamTotal(int team) {
    final run = event.team(team);
    final mission = team == session.teamNumber ? session.missionScore : 0;
    final presentation = run.presentationPoints ??
        (team == session.teamNumber ? session.presentationScore : 0);
    return mission + presentation + run.manualDelta;
  }

  Future<void> setProfile(String name, String school) async {
    session.playerName = name.trim();
    session.school = school.trim();
    await _save();
  }

  Future<void> joinTeam(int number) async {
    session.teamNumber = number;
    _cachePhotos();
    _applyUnlocks();
    await _save(includeEvent: true);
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
    final team = session.teamNumber;
    if (team != null) {
      final run = event.team(team);
      run.latitude = lat;
      run.longitude = lon;
    }
    notifyListeners();
  }

  Future<void> addGroupPhoto(int order, Uint8List bytes) async {
    if (bytes.isEmpty) {
      return;
    }
    photos.put('group-$order', bytes);
    final team = session.teamNumber;
    if (team != null) {
      final station = event.team(team).station(order);
      station.photo = bytes;
      station.status = PhotoCheck.pending;
      station.secretShot = false;
      station.secretOptOut = false;
      station.raised = false;
    }
    final work = session.work(order);
    work.groupPhoto = false;
    work.raised = false;
    _applyUnlocks();
    await _save(includeEvent: true);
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
    _promoteSecretShots();
    _applyUnlocks();
    await _save(includeEvent: true);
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

  Future<void> judgePhoto({
    required int team,
    required int order,
    required bool correct,
  }) async {
    final station = event.team(team).station(order);
    if (correct) {
      station.status = PhotoCheck.correct;
      station.secretOptOut = false;
      final released = team == session.teamNumber && session.secretReleased;
      station.raised = event.isSecret(order) && released;
      station.secretShot = event.isSecret(order) &&
          (team != session.teamNumber || session.secretReleased);
    } else {
      station.status = PhotoCheck.rejected;
      station.secretShot = false;
      station.secretOptOut = false;
      station.raised = false;
    }
    _applyUnlocks();
    await _save(includeEvent: true);
  }

  Future<void> setOrganiserPhoto(int order, Uint8List bytes) async {
    if (bytes.isEmpty) {
      return;
    }
    event.organiserPhotos[order] = bytes;
    photos.put('organiser-$order', bytes);
    await _save(includeEvent: true);
  }

  Future<void> clearOrganiserPhoto(int order) async {
    event.organiserPhotos.remove(order);
    photos.remove('organiser-$order');
    await _save(includeEvent: true);
  }

  Future<void> startEvent() async {
    event.phase = EventPhase.running;
    await _save(includeEvent: true);
  }

  Future<void> pauseEvent() async {
    event.phase = EventPhase.paused;
    await _save(includeEvent: true);
  }

  Future<void> releaseLeaderboard() async {
    event.leaderboardReleased = true;
    await _save(includeEvent: true);
  }

  Future<void> markCentreReturn() async {
    event.centreReturned = true;
    await _save(includeEvent: true);
  }

  Future<void> adjustScore(int team, int delta) async {
    event.team(team).manualDelta += delta;
    await _save(includeEvent: true);
  }

  Future<void> setPresentationPoints(int team, int points) async {
    event.team(team).presentationPoints = points;
    await _save(includeEvent: true);
  }

  Future<void> setStationSecret(int order, bool enabled) async {
    if (enabled) {
      event.secretOrders.add(order);
      _promoteSecretShots();
    } else {
      event.secretOrders.remove(order);
      for (final run in event.teams.values) {
        run.station(order).secretShot = false;
      }
    }
    _applyUnlocks();
    await _save(includeEvent: true);
  }

  Future<void> setSecretShot(int team, int order, bool value) async {
    final station = event.team(team).station(order);
    station.secretShot = value;
    station.secretOptOut = !value;
    _applyUnlocks();
    await _save(includeEvent: true);
  }

  Future<void> playAgain() async {
    final team = session.teamNumber;
    session = PlaySession();
    if (team != null) {
      event.teams[team] = TeamRun();
    }
    photos.clear();
    _cachePhotos();
    latitude = null;
    longitude = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
      await prefs.setString(_eventKey, jsonEncode(event.toJson()));
    } catch (error) {
      debugPrint('Session clear failed: $error');
    }
    notifyListeners();
  }

  /// Clears this run's scores, submissions and clock.
  /// Organiser reference photos and the secret-station picks stay.
  Future<void> resetRun() async {
    final keptPhotos = Map<int, Uint8List>.from(event.organiserPhotos);
    final keptSecrets = Set<int>.from(event.secretOrders);
    session = PlaySession();
    event = EventState(
      secretOrders: keptSecrets,
      organiserPhotos: keptPhotos,
    );
    photos.clear();
    _cachePhotos();
    latitude = null;
    longitude = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
      await prefs.setString(_eventKey, jsonEncode(event.toJson()));
    } catch (error) {
      debugPrint('Run reset failed: $error');
    }
    notifyListeners();
  }

  bool boardVisible(DateTime now) =>
      event.leaderboardReleased ||
      leaderboardOpen(now, preview: session.previewBoard);

  List<BoardRow> boardRows() {
    final rows = <BoardRow>[
      for (var team = 1; team <= kTeamCount; team++)
        BoardRow(team: team, score: teamTotal(team), example: false),
    ];
    rows.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) {
        return byScore;
      }
      return a.team.compareTo(b.team);
    });
    return rows;
  }
}
