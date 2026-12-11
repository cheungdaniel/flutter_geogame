import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/tram_line.dart';

/// Everything the organiser controls for one run.
///
/// Stored on this phone only, next to the participant session.
/// Nothing here is sent to another device.
const String kDeviceOnlyNote = '全部紀錄只喺呢部機。其他電話睇唔到，亦未有伺服器同步。';

enum EventPhase { idle, running, paused }

enum PhotoCheck { none, pending, correct, rejected }

class PhotoSlot {
  const PhotoSlot(this.team, this.order);

  final int team;
  final int order;
}

class SecretClash {
  const SecretClash(this.order, this.teams);

  final int order;
  final List<int> teams;
}

class StationCheck {
  StationCheck({
    this.status = PhotoCheck.none,
    this.secretShot = false,
    this.secretOptOut = false,
    this.raised = false,
    this.photo,
  });

  PhotoCheck status;
  bool secretShot;

  /// Organiser turned this team's secret photo off, so a later
  /// unlock must not switch it back on.
  bool secretOptOut;

  /// Score boost, frozen when the organiser accepts the photo.
  bool raised;
  Uint8List? photo;

  Map<String, dynamic> toJson() => {
        'status': status.name,
        'secretShot': secretShot,
        'secretOptOut': secretOptOut,
        'raised': raised,
        if (photo != null && photo!.isNotEmpty) 'photo': base64Encode(photo!),
      };

  factory StationCheck.fromJson(Map<String, dynamic> json) {
    return StationCheck(
      status: _photoCheck(json['status']?.toString()),
      secretShot: json['secretShot'] == true,
      secretOptOut: json['secretOptOut'] == true,
      raised: json['raised'] == true,
      photo: _bytes(json['photo']),
    );
  }
}

class TeamRun {
  TeamRun({
    this.manualDelta = 0,
    this.presentationPoints,
    this.latitude,
    this.longitude,
    Map<int, StationCheck>? stations,
  }) : stations = stations ?? <int, StationCheck>{};

  int manualDelta;
  int? presentationPoints;

  /// Latest fix seen on this phone. Not written to storage.
  double? latitude;
  double? longitude;
  Map<int, StationCheck> stations;

  StationCheck station(int order) =>
      stations.putIfAbsent(order, StationCheck.new);

  Map<String, dynamic> toJson() {
    final encoded = <String, dynamic>{};
    stations.forEach((order, station) {
      final empty = station.status == PhotoCheck.none &&
          !station.secretShot &&
          !station.secretOptOut &&
          !station.raised &&
          (station.photo == null || station.photo!.isEmpty);
      if (empty) {
        return;
      }
      encoded['$order'] = station.toJson();
    });
    return {
      'manualDelta': manualDelta,
      'presentationPoints': presentationPoints,
      'stations': encoded,
    };
  }

  factory TeamRun.fromJson(Map<String, dynamic> json) {
    final stations = <int, StationCheck>{};
    final raw = json['stations'];
    if (raw is Map) {
      raw.forEach((key, value) {
        final order = int.tryParse(key.toString());
        if (order != null && value is Map) {
          stations[order] =
              StationCheck.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }
    return TeamRun(
      manualDelta:
          json['manualDelta'] is num ? (json['manualDelta'] as num).toInt() : 0,
      presentationPoints: json['presentationPoints'] is num
          ? (json['presentationPoints'] as num).toInt()
          : null,
      stations: stations,
    );
  }
}

Set<int> defaultSecretOrders() => <int>{
      for (final stop in kTramStops)
        if (stop.secretCandidate) stop.order,
    };

class EventState {
  EventState({
    this.phase = EventPhase.idle,
    this.leaderboardReleased = false,
    this.centreReturned = false,
    Set<int>? secretOrders,
    Map<int, TeamRun>? teams,
    Map<int, Uint8List>? organiserPhotos,
  })  : secretOrders = secretOrders ?? defaultSecretOrders(),
        teams = teams ??
            <int, TeamRun>{
              for (var team = 1; team <= kTeamCount; team++) team: TeamRun(),
            },
        organiserPhotos = organiserPhotos ?? <int, Uint8List>{};

  EventPhase phase;
  bool leaderboardReleased;
  bool centreReturned;
  Set<int> secretOrders;
  Map<int, TeamRun> teams;
  Map<int, Uint8List> organiserPhotos;

  bool get running => phase == EventPhase.running;

  bool get paused => phase == EventPhase.paused;

  TeamRun team(int number) => teams.putIfAbsent(number, TeamRun.new);

  bool isSecret(int order) => secretOrders.contains(order);

  int secretShotCount(int order) {
    var count = 0;
    for (var number = 1; number <= kTeamCount; number++) {
      if (team(number).station(order).secretShot) {
        count += 1;
      }
    }
    return count;
  }

  bool cancelledFor(int teamNumber, int order) {
    if (!isSecret(order)) {
      return false;
    }
    if (!team(teamNumber).station(order).secretShot) {
      return false;
    }
    return secretShotCount(order) >= 2;
  }

  List<PhotoSlot> pendingSlots() {
    final slots = <PhotoSlot>[];
    for (var number = 1; number <= kTeamCount; number++) {
      for (final stop in kTramStops) {
        if (team(number).station(stop.order).status == PhotoCheck.pending) {
          slots.add(PhotoSlot(number, stop.order));
        }
      }
    }
    return slots;
  }

  List<SecretClash> clashes() {
    final found = <SecretClash>[];
    for (final stop in kTramStops) {
      if (!isSecret(stop.order)) {
        continue;
      }
      final numbers = <int>[
        for (var number = 1; number <= kTeamCount; number++)
          if (team(number).station(stop.order).secretShot) number,
      ];
      if (numbers.length >= 2) {
        found.add(SecretClash(stop.order, numbers));
      }
    }
    return found;
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'phase': phase.name,
        'leaderboardReleased': leaderboardReleased,
        'centreReturned': centreReturned,
        'secretOrders': (secretOrders.toList()..sort()),
        'organiserPhotos': organiserPhotos.map(
          (order, bytes) => MapEntry('$order', base64Encode(bytes)),
        ),
        'teams': teams.map(
          (number, run) => MapEntry('$number', run.toJson()),
        ),
      };

  factory EventState.fromJson(Map<String, dynamic> json) {
    final secrets = <int>{};
    final rawSecrets = json['secretOrders'];
    if (rawSecrets is List) {
      for (final item in rawSecrets) {
        if (item is num) {
          secrets.add(item.toInt());
        }
      }
    }
    final teams = <int, TeamRun>{};
    final rawTeams = json['teams'];
    if (rawTeams is Map) {
      rawTeams.forEach((key, value) {
        final number = int.tryParse(key.toString());
        if (number != null && value is Map) {
          teams[number] = TeamRun.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }
    final photos = <int, Uint8List>{};
    final rawPhotos = json['organiserPhotos'];
    if (rawPhotos is Map) {
      rawPhotos.forEach((key, value) {
        final order = int.tryParse(key.toString());
        final bytes = _bytes(value);
        if (order != null && bytes != null && bytes.isNotEmpty) {
          photos[order] = bytes;
        }
      });
    }
    final state = EventState(
      phase: _phase(json['phase']?.toString()),
      leaderboardReleased: json['leaderboardReleased'] == true,
      centreReturned: json['centreReturned'] == true,
      secretOrders: rawSecrets is List ? secrets : null,
      teams: teams,
      organiserPhotos: photos,
    );
    for (var number = 1; number <= kTeamCount; number++) {
      state.teams.putIfAbsent(number, TeamRun.new);
    }
    return state;
  }
}

String teamZh(int team) {
  const names = <String>['', '一', '二', '三', '四', '五', '六'];
  if (team < 1 || team >= names.length) {
    return '$team';
  }
  return names[team];
}

String teamLabel(int team) => '第${teamZh(team)}隊';

EventPhase _phase(String? name) {
  for (final phase in EventPhase.values) {
    if (phase.name == name) {
      return phase;
    }
  }
  return EventPhase.idle;
}

PhotoCheck _photoCheck(String? name) {
  for (final status in PhotoCheck.values) {
    if (status.name == name) {
      return status;
    }
  }
  return PhotoCheck.none;
}

Uint8List? _bytes(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  try {
    return Uint8List.fromList(base64Decode(value));
  } catch (_) {
    return null;
  }
}
