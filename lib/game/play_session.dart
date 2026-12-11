import 'dart:typed_data';

import 'package:flutter_geogame/game/tram_line.dart';

class StopWork {
  StopWork({
    this.groupPhoto = false,
    this.photo = false,
    this.research = false,
    this.researchAnswer = '',
    this.prNotes = '',
    this.prFilm = false,
    this.financeNote = '',
    this.raised = false,
    this.cancelled = false,
  });

  bool groupPhoto;
  bool photo;
  bool research;
  String researchAnswer;
  String prNotes;
  bool prFilm;
  String financeNote;
  bool raised;
  bool cancelled;

  bool get prDone => prNotes.trim().isNotEmpty || prFilm;

  StopScore get score => StopScore(
        photo: photo,
        research: research,
        prNotes: prDone && !prFilm,
        prFilm: prFilm,
        raised: raised,
        cancelled: cancelled,
      );

  Map<String, dynamic> toJson() => {
        'groupPhoto': groupPhoto,
        'photo': photo,
        'research': research,
        'researchAnswer': researchAnswer,
        'prNotes': prNotes,
        'prFilm': prFilm,
        'financeNote': financeNote,
        'raised': raised,
        'cancelled': cancelled,
      };

  factory StopWork.fromJson(Map<String, dynamic> json) {
    return StopWork(
      groupPhoto: json['groupPhoto'] == true,
      photo: json['photo'] == true,
      research: json['research'] == true,
      researchAnswer: (json['researchAnswer'] ?? '').toString(),
      prNotes: (json['prNotes'] ?? '').toString(),
      prFilm: json['prFilm'] == true,
      financeNote: (json['financeNote'] ?? '').toString(),
      raised: json['raised'] == true,
      cancelled: json['cancelled'] == true,
    );
  }
}

class PlaySession {
  PlaySession({
    this.playerName = '',
    this.school = '',
    this.teamNumber,
    this.isCaptain = false,
    this.roleId,
    this.testerArrive = false,
    this.previewBoard = false,
    this.presentationThemes = 0,
    this.presentationInterviews = false,
    this.presentationSubmitted = false,
    Map<int, StopWork>? stops,
    this.completedOrders = const <int>[],
    this.currentOrder = 5,
  }) : stops = stops ?? <int, StopWork>{};

  String playerName;
  String school;
  int? teamNumber;
  bool isCaptain;
  String? roleId;
  bool testerArrive;
  bool previewBoard;
  int presentationThemes;
  bool presentationInterviews;
  bool presentationSubmitted;
  Map<int, StopWork> stops;
  List<int> completedOrders;

  /// The stop the team is heading to. Starts at 租庇利街, the core.
  int currentOrder;

  bool get hasProfile =>
      playerName.trim().isNotEmpty && school.trim().isNotEmpty;

  bool get secretReleased => completedOrders.length >= 2;

  StopWork work(int order) => stops.putIfAbsent(order, StopWork.new);

  int get missionScore =>
      stops.values.fold(0, (sum, work) => sum + work.score.points);

  int get presentationScore => presentationSubmitted
      ? presentationCredit(
          themes: presentationThemes,
          usedInterviews: presentationInterviews,
        )
      : 0;

  int get totalScore => missionScore + presentationScore;

  Map<String, dynamic> toJson() => {
        'v': 2,
        'playerName': playerName,
        'school': school,
        'teamNumber': teamNumber,
        'isCaptain': isCaptain,
        'roleId': roleId,
        'testerArrive': testerArrive,
        'previewBoard': previewBoard,
        'presentationThemes': presentationThemes,
        'presentationInterviews': presentationInterviews,
        'presentationSubmitted': presentationSubmitted,
        'completedOrders': completedOrders,
        'currentOrder': currentOrder,
        'stops':
            stops.map((key, value) => MapEntry(key.toString(), value.toJson())),
      };

  factory PlaySession.fromJson(Map<String, dynamic> json) {
    final rawStops = json['stops'];
    final stops = <int, StopWork>{};
    if (rawStops is Map) {
      rawStops.forEach((key, value) {
        final order = int.tryParse(key.toString());
        if (order != null && value is Map) {
          stops[order] = StopWork.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }
    final completed = json['completedOrders'];
    return PlaySession(
      playerName: (json['playerName'] ?? '').toString(),
      school: (json['school'] ?? '').toString(),
      teamNumber: json['teamNumber'] is num
          ? (json['teamNumber'] as num).toInt()
          : null,
      isCaptain: json['isCaptain'] == true,
      roleId: json['roleId']?.toString(),
      testerArrive: json['testerArrive'] == true,
      previewBoard: json['previewBoard'] == true,
      presentationThemes: json['presentationThemes'] is num
          ? (json['presentationThemes'] as num).toInt()
          : 0,
      presentationInterviews: json['presentationInterviews'] == true,
      presentationSubmitted: json['presentationSubmitted'] == true,
      stops: stops,
      completedOrders: completed is List
          ? completed.map((item) => (item as num).toInt()).toList()
          : <int>[],
      currentOrder: json['currentOrder'] is num
          ? (json['currentOrder'] as num).toInt()
          : 5,
    );
  }
}

/// In-memory photos. Not written to local storage.
class PhotoBin {
  final Map<String, Uint8List> bytes = <String, Uint8List>{};

  void put(String key, Uint8List data) => bytes[key] = data;

  Uint8List? get(String key) => bytes[key];

  void remove(String key) => bytes.remove(key);

  void clear() => bytes.clear();
}
