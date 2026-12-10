import 'package:flutter_geogame/models/hunt_role.dart';

enum MediaKind { photo, video }

enum AnswerOutcome { locked, empty, wrong, advanced, finished }

enum LocationLock {
  preview,
  serviceOff,
  denied,
  noFix,
  inaccurate,
  tooFar,
  warmingUp,
  ready,
}

class MediaRecord {
  final String id;
  final String stageId;
  final MediaKind kind;
  final String name;

  const MediaRecord({
    required this.id,
    required this.stageId,
    required this.kind,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'stageId': stageId,
        'kind': kind.name,
        'name': name,
      };

  factory MediaRecord.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind']?.toString();
    return MediaRecord(
      id: (json['id'] ?? '').toString(),
      stageId: (json['stageId'] ?? '').toString(),
      kind:
          kindName == MediaKind.video.name ? MediaKind.video : MediaKind.photo,
      name: (json['name'] ?? '').toString(),
    );
  }
}

class GameSession {
  String playerName;
  String school;
  int? teamNumber;
  HuntRole? role;
  bool previewMode;
  int? startedAtEpochMs;
  int? finishedAtEpochMs;
  int score;
  List<String> completedStageIds;
  Map<String, String> researchNotes;
  Map<String, String> financeNotes;
  Map<String, String> interviewNotes;
  Map<String, List<String>> leaderChecks;
  List<MediaRecord> media;

  GameSession({
    this.playerName = '',
    this.school = '',
    this.teamNumber,
    this.role,
    this.previewMode = false,
    this.startedAtEpochMs,
    this.finishedAtEpochMs,
    this.score = 0,
    List<String>? completedStageIds,
    Map<String, String>? researchNotes,
    Map<String, String>? financeNotes,
    Map<String, String>? interviewNotes,
    Map<String, List<String>>? leaderChecks,
    List<MediaRecord>? media,
  })  : completedStageIds = completedStageIds ?? <String>[],
        researchNotes = researchNotes ?? <String, String>{},
        financeNotes = financeNotes ?? <String, String>{},
        interviewNotes = interviewNotes ?? <String, String>{},
        leaderChecks = leaderChecks ?? <String, List<String>>{},
        media = media ?? <MediaRecord>[];

  bool get isStarted => startedAtEpochMs != null;

  bool get isFinished => finishedAtEpochMs != null;

  bool get hasProfile =>
      playerName.trim().isNotEmpty && school.trim().isNotEmpty;

  Duration elapsedAt(DateTime now) {
    final started = startedAtEpochMs;
    if (started == null) {
      return Duration.zero;
    }
    final endMs = finishedAtEpochMs ?? now.millisecondsSinceEpoch;
    final delta = endMs - started;
    if (delta <= 0) {
      return Duration.zero;
    }
    return Duration(milliseconds: delta);
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'playerName': playerName,
        'school': school,
        'teamNumber': teamNumber,
        'role': role?.name,
        'previewMode': previewMode,
        'startedAtEpochMs': startedAtEpochMs,
        'finishedAtEpochMs': finishedAtEpochMs,
        'score': score,
        'completedStageIds': completedStageIds,
        'researchNotes': researchNotes,
        'financeNotes': financeNotes,
        'interviewNotes': interviewNotes,
        'leaderChecks': leaderChecks,
        'media': media.map((item) => item.toJson()).toList(),
      };

  factory GameSession.fromJson(Map<String, dynamic> json) {
    Map<String, String> stringMap(dynamic raw) {
      if (raw is! Map) {
        return <String, String>{};
      }
      return raw.map(
          (key, value) => MapEntry(key.toString(), value?.toString() ?? ''));
    }

    Map<String, List<String>> checks(dynamic raw) {
      if (raw is! Map) {
        return <String, List<String>>{};
      }
      return raw.map((key, value) {
        final items = value is List
            ? value.map((item) => item.toString()).toList()
            : <String>[];
        return MapEntry(key.toString(), items);
      });
    }

    final mediaRaw = json['media'];
    return GameSession(
      playerName: (json['playerName'] ?? '').toString(),
      school: (json['school'] ?? '').toString(),
      teamNumber: json['teamNumber'] is num
          ? (json['teamNumber'] as num).toInt()
          : null,
      role: huntRoleFromId(json['role']?.toString()),
      previewMode: json['previewMode'] == true,
      startedAtEpochMs: json['startedAtEpochMs'] is num
          ? (json['startedAtEpochMs'] as num).toInt()
          : null,
      finishedAtEpochMs: json['finishedAtEpochMs'] is num
          ? (json['finishedAtEpochMs'] as num).toInt()
          : null,
      score: json['score'] is num ? (json['score'] as num).toInt() : 0,
      completedStageIds: json['completedStageIds'] is List
          ? (json['completedStageIds'] as List)
              .map((item) => item.toString())
              .toList()
          : <String>[],
      researchNotes: stringMap(json['researchNotes']),
      financeNotes: stringMap(json['financeNotes']),
      interviewNotes: stringMap(json['interviewNotes']),
      leaderChecks: checks(json['leaderChecks']),
      media: mediaRaw is List
          ? mediaRaw
              .whereType<Map>()
              .map(
                  (row) => MediaRecord.fromJson(Map<String, dynamic>.from(row)))
              .toList()
          : <MediaRecord>[],
    );
  }
}
