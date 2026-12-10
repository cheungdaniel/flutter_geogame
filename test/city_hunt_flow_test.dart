import 'dart:io';
import 'dart:math';

import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/models/game_session.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/services/answer_check.dart';
import 'package:flutter_geogame/services/distance_utils.dart';
import 'package:flutter_geogame/services/route_repository.dart';
import 'package:flutter_geogame/services/session_store.dart';
import 'package:flutter_geogame/state/hunt_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('haversine matches the street-market to stone-slab gap', () {
    expect(
        distanceMeters(
            lat1: 22.283828,
            lon1: 114.155419,
            lat2: 22.283828,
            lon2: 114.155419),
        0);
    final meters = distanceMeters(
      lat1: 22.283828,
      lon1: 114.155419,
      lat2: 22.282881,
      lon2: 114.155341,
    );
    expect(meters, closeTo(105.6, 1));
    expect(isWithinUnlockRadius(35.4, 35), isTrue);
    expect(isWithinUnlockRadius(35.6, 35), isFalse);
  });

  test('answers keep Chinese literal and ignore ASCII case', () {
    expect(answersMatch('中環街市', ' 中環街市 '), isTrue);
    expect(answersMatch('藍4', '藍4'), isTrue);
    expect(answersMatch('藍4', '蓝4'), isFalse);
    expect(answersMatch('藍4', '藍４'), isFalse);
    expect(answersMatch('Peak', 'peak'), isTrue);
  });

  test('city hunt route is the five-stage island walk', () {
    final route = parseRoute(
        File('assets/routes/hk_island_city_hunt_demo.json').readAsStringSync());
    expect(route.stages.map((stage) => stage.title).toList(), <String>[
      '中環街市',
      '石板街',
      '大館',
      '灣仔藍屋',
      '維園女皇銅像',
    ]);
    expect(route.stages.map((stage) => stage.passcode).toList(), <String>[
      '中環街市',
      '石板街',
      '大館',
      '藍4',
      '維多利亞',
    ]);
    expect(
        route.stages.every((stage) => stage.unlockRadiusMeters == 35), isTrue);
    expect(route.totalPoints, 1000);
    expect(route.stages.last.isFinal, isTrue);
    for (final stage in route.stages) {
      expect(stage.latitude, inInclusiveRange(22.27, 22.29));
      expect(stage.longitude, inInclusiveRange(114.15, 114.20));
    }
  });

  test('team count is the single knob and roles are not a numbered rank', () {
    expect(kTeamCount, 6);
    expect(HuntTeam.all().length, kTeamCount);
    expect(HuntTeam.all().map((team) => team.name).toList(), <String>[
      '第一隊',
      '第二隊',
      '第三隊',
      '第四隊',
      '第五隊',
      '第六隊',
    ]);
    expect(HuntRole.values.length, 5);
    expect(HuntRole.values.first, isNot(0));
  });

  test('preview flow registers, draws a team and role, then scores 1000',
      () async {
    final route = parseRoute(
        File('assets/routes/hk_island_city_hunt_demo.json').readAsStringSync());
    final store = MemorySessionStore();
    final hunt = HuntController(store: store, random: Random(7), route: route);
    await hunt.setProfile(name: '陳小明', school: '香港中學');
    final team = hunt.rollTeamNumber();
    await hunt.joinTeam(team);
    expect(team, inInclusiveRange(1, kTeamCount));
    await hunt.chooseCaptain(false);
    final role = hunt.rollRole();
    expect(role, isNot(HuntRole.leader));
    await hunt.assignRole(role);
    await hunt.setPreview(true);
    await hunt.startHunt();
    expect(hunt.canUnlock, isTrue);

    for (final stage in route.stages) {
      expect(await hunt.submitAnswer('唔係'), AnswerOutcome.wrong);
      final outcome = await hunt.submitAnswer(' ${stage.passcode} ');
      expect(outcome,
          stage.isFinal ? AnswerOutcome.finished : AnswerOutcome.advanced);
    }

    expect(hunt.session.score, 1000);
    expect(hunt.session.isFinished, isTrue);
    expect(hunt.currentStage, isNull);
    final restored = await store.load();
    expect(restored?.playerName, '陳小明');
    expect(restored?.score, 1000);
    expect(restored?.role, role);
  });

  test('gps unlock waits for three accurate samples inside the radius',
      () async {
    final route = parseRoute(
        File('assets/routes/hk_island_city_hunt_demo.json').readAsStringSync());
    final hunt = HuntController(store: MemorySessionStore(), route: route);
    await hunt.setProfile(name: '陳小明', school: '香港中學');
    await hunt.joinTeam(1);
    await hunt.chooseCaptain(true);
    await hunt.startHunt();
    final stage = hunt.currentStage!;

    hunt.onLocation(
        latitude: stage.latitude,
        longitude: stage.longitude,
        accuracyMeters: 80);
    expect(hunt.locationLock, LocationLock.inaccurate);
    expect(hunt.canUnlock, isFalse);
    expect(await hunt.submitAnswer(stage.passcode), AnswerOutcome.locked);

    hunt.onLocation(latitude: 22.20, longitude: 114.10, accuracyMeters: 8);
    expect(hunt.locationLock, LocationLock.tooFar);
    expect(hunt.distanceMeters!, greaterThan(35));

    for (var i = 0; i < kUnlockStableSamples - 1; i++) {
      hunt.onLocation(
          latitude: stage.latitude,
          longitude: stage.longitude,
          accuracyMeters: 8);
      expect(hunt.canUnlock, isFalse);
    }
    hunt.onLocation(
        latitude: stage.latitude,
        longitude: stage.longitude,
        accuracyMeters: 8);
    expect(hunt.locationLock, LocationLock.ready);
    expect(await hunt.submitAnswer(stage.passcode), AnswerOutcome.advanced);
    expect(hunt.session.score, stage.points);
    expect(hunt.currentStage?.id, 'hk02');
  });
}
