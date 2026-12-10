import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/models/game_session.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/models/stage.dart';
import 'package:flutter_geogame/services/answer_check.dart';
import 'package:flutter_geogame/services/distance_utils.dart' as geo;
import 'package:flutter_geogame/services/session_store.dart';

class HuntController extends ChangeNotifier {
  HuntController({
    required SessionStore store,
    Random? random,
    HuntRoute? route,
  })  : _store = store,
        _random = random ?? Random(),
        _route = route;

  final SessionStore _store;
  final Random _random;
  HuntRoute? _route;
  GameSession session = GameSession();
  bool ready = false;
  String? loadError;

  double? latitude;
  double? longitude;
  double? accuracyMeters;
  bool locationDenied = false;
  bool locationServiceOff = false;
  int _stableInside = 0;

  final Map<String, Uint8List> mediaBytes = <String, Uint8List>{};
  final Map<String, String> mediaPaths = <String, String>{};

  HuntRoute? get route => _route;

  Stage? get currentStage {
    final hunt = _route;
    if (hunt == null) {
      return null;
    }
    for (final stage in hunt.stages) {
      if (!session.completedStageIds.contains(stage.id)) {
        return stage;
      }
    }
    return null;
  }

  int get stageNumber {
    final stage = currentStage;
    if (stage != null) {
      return stage.order;
    }
    return _route?.stages.length ?? 0;
  }

  int get stageTotal => _route?.stages.length ?? 0;

  double? get distanceMeters {
    final stage = currentStage;
    final lat = latitude;
    final lon = longitude;
    if (stage == null || lat == null || lon == null) {
      return null;
    }
    return distanceMetersBetween(stage, lat, lon);
  }

  LocationLock get locationLock {
    if (session.previewMode) {
      return LocationLock.preview;
    }
    if (locationServiceOff) {
      return LocationLock.serviceOff;
    }
    if (locationDenied) {
      return LocationLock.denied;
    }
    final stage = currentStage;
    final meters = distanceMeters;
    if (stage == null || meters == null) {
      return LocationLock.noFix;
    }
    if (!_accuracyOk(stage)) {
      return LocationLock.inaccurate;
    }
    if (!geo.isWithinUnlockRadius(meters, stage.unlockRadiusMeters)) {
      return LocationLock.tooFar;
    }
    if (_stableInside < kUnlockStableSamples) {
      return LocationLock.warmingUp;
    }
    return LocationLock.ready;
  }

  bool get canUnlock {
    final lock = locationLock;
    return lock == LocationLock.ready || lock == LocationLock.preview;
  }

  void setRoute(HuntRoute route) {
    _route = route;
    notifyListeners();
  }

  Future<void> bootstrap(Future<HuntRoute> Function() loadRoute) async {
    try {
      _route ??= await loadRoute();
      session = await _store.load() ?? GameSession();
      loadError = null;
    } catch (error) {
      loadError = error.toString();
    }
    ready = true;
    notifyListeners();
  }

  Future<void> setPreview(bool value) async {
    session.previewMode = value;
    _recountStable();
    await _persist();
  }

  Future<void> setProfile(
      {required String name, required String school}) async {
    session.playerName = name.trim();
    session.school = school.trim();
    await _persist();
  }

  Future<void> joinTeam(int number) async {
    session.teamNumber = number;
    await _persist();
  }

  int rollTeamNumber() => _random.nextInt(kTeamCount) + 1;

  Future<void> chooseCaptain(bool isCaptain) async {
    session.role = isCaptain ? HuntRole.leader : null;
    await _persist();
  }

  HuntRole rollRole() {
    final pool =
        HuntRole.values.where((role) => role != HuntRole.leader).toList();
    return pool[_random.nextInt(pool.length)];
  }

  Future<void> assignRole(HuntRole role) async {
    session.role = role;
    await _persist();
  }

  Future<void> startHunt() async {
    session.startedAtEpochMs ??= DateTime.now().millisecondsSinceEpoch;
    session.finishedAtEpochMs = null;
    await _persist();
  }

  void onLocation({
    required double latitude,
    required double longitude,
    double? accuracyMeters,
  }) {
    this.latitude = latitude;
    this.longitude = longitude;
    this.accuracyMeters = accuracyMeters;
    locationDenied = false;
    locationServiceOff = false;
    _recountStable();
    notifyListeners();
  }

  void onLocationProblem({required bool denied, required bool serviceOff}) {
    locationDenied = denied;
    locationServiceOff = serviceOff;
    if (denied || serviceOff) {
      latitude = null;
      longitude = null;
      _stableInside = 0;
    }
    notifyListeners();
  }

  Future<AnswerOutcome> submitAnswer(String raw) async {
    final stage = currentStage;
    if (stage == null || session.isFinished) {
      return AnswerOutcome.locked;
    }
    if (!canUnlock) {
      return AnswerOutcome.locked;
    }
    if (raw.trim().isEmpty) {
      return AnswerOutcome.empty;
    }
    if (!answersMatch(stage.passcode, raw)) {
      return AnswerOutcome.wrong;
    }
    if (!session.completedStageIds.contains(stage.id)) {
      session.completedStageIds = List<String>.from(session.completedStageIds)
        ..add(stage.id);
      session.score += stage.points;
    }
    _stableInside = 0;
    final finished = currentStage == null;
    if (finished) {
      session.finishedAtEpochMs = DateTime.now().millisecondsSinceEpoch;
    }
    await _persist();
    return finished ? AnswerOutcome.finished : AnswerOutcome.advanced;
  }

  Future<void> setResearchNote(String stageId, String text) async {
    session.researchNotes[stageId] = text;
    await _persist();
  }

  Future<void> setFinanceNote(String stageId, String text) async {
    session.financeNotes[stageId] = text;
    await _persist();
  }

  Future<void> setInterviewNote(String stageId, String text) async {
    session.interviewNotes[stageId] = text;
    await _persist();
  }

  Future<void> toggleLeaderCheck(String stageId, String key) async {
    final current =
        List<String>.from(session.leaderChecks[stageId] ?? const <String>[]);
    if (current.contains(key)) {
      current.remove(key);
    } else {
      current.add(key);
    }
    session.leaderChecks[stageId] = current;
    await _persist();
  }

  Future<MediaRecord> addMedia({
    required String stageId,
    required MediaKind kind,
    required String name,
    Uint8List? bytes,
    String? path,
  }) async {
    final record = MediaRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      stageId: stageId,
      kind: kind,
      name: name,
    );
    session.media = List<MediaRecord>.from(session.media)..add(record);
    if (bytes != null) {
      mediaBytes[record.id] = bytes;
    }
    if (path != null && path.isNotEmpty) {
      mediaPaths[record.id] = path;
    }
    await _persist();
    return record;
  }

  Future<void> removeMedia(String id) async {
    session.media = session.media.where((item) => item.id != id).toList();
    mediaBytes.remove(id);
    mediaPaths.remove(id);
    await _persist();
  }

  Future<void> playAgain() async {
    session = GameSession();
    mediaBytes.clear();
    mediaPaths.clear();
    latitude = null;
    longitude = null;
    accuracyMeters = null;
    locationDenied = false;
    locationServiceOff = false;
    _stableInside = 0;
    await _store.clear();
    notifyListeners();
  }

  bool _accuracyOk(Stage stage) {
    final accuracy = accuracyMeters;
    if (accuracy == null || accuracy <= 0) {
      return true;
    }
    final limit =
        max(stage.unlockRadiusMeters.toDouble(), kMinUsableAccuracyMeters);
    return accuracy <= limit;
  }

  void _recountStable() {
    final stage = currentStage;
    final meters = distanceMeters;
    if (stage == null ||
        meters == null ||
        !_accuracyOk(stage) ||
        !geo.isWithinUnlockRadius(meters, stage.unlockRadiusMeters)) {
      _stableInside = 0;
      return;
    }
    _stableInside += 1;
  }

  double distanceMetersBetween(Stage stage, double lat, double lon) {
    return geo.distanceMeters(
      lat1: lat,
      lon1: lon,
      lat2: stage.latitude,
      lon2: stage.longitude,
    );
  }

  Future<void> _persist() async {
    await _store.save(session);
    notifyListeners();
  }
}
