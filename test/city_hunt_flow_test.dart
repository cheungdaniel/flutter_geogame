import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/state/play_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ten tram stops run west to east in game order', () {
    expect(kTramStops.length, 10);
    expect(kTramStops.map((stop) => stop.name).toList(), <String>[
      '港澳碼頭',
      '上環（西港城）總站',
      '禧利街',
      '機利文街',
      '租庇利街',
      '砵甸乍街',
      '畢打街',
      '雪廠街',
      '銀行街',
      '美利道',
    ]);
    for (final stop in kTramStops) {
      expect(stop.latitude, inInclusiveRange(22.27, 22.29));
      expect(stop.longitude, inInclusiveRange(114.14, 114.17));
    }
  });

  test('dice steps follow stop order, not the prototype label', () {
    expect(stepsBetween(5, 8), 3);
    expect(stepsBetween(6, 8), 2);
    final fromJubilee = landFromDice(5, 2);
    expect(fromJubilee.landOrder, 7);
    expect(fromJubilee.choiceOrders, <int>[7, 8]);
    final toEnd = landFromDice(9, 6);
    expect(toEnd.landOrder, 10);
    expect(toEnd.choiceOrders, <int>[10]);
  });

  test('credits rise at a secret stop and 20 is only the raised film score',
      () {
    expect(missionCredit(MissionKind.photo, raised: false), 5);
    expect(missionCredit(MissionKind.research, raised: false), 10);
    expect(missionCredit(MissionKind.prNotes, raised: false), 5);
    expect(missionCredit(MissionKind.prFilm, raised: false), 15);
    expect(missionCredit(MissionKind.photo, raised: true), 10);
    expect(missionCredit(MissionKind.research, raised: true), 15);
    expect(missionCredit(MissionKind.prFilm, raised: true), 20);
    const cancelled = StopScore(
      photo: true,
      research: true,
      prNotes: false,
      prFilm: true,
      raised: true,
      cancelled: true,
    );
    expect(cancelled.points, 0);
  });

  test('leaderboard stays shut until 12:45 unless the tester previews it', () {
    expect(leaderboardOpen(DateTime(2026, 12, 10, 12, 44), preview: false),
        isFalse);
    expect(leaderboardOpen(DateTime(2026, 12, 10, 12, 45), preview: false),
        isTrue);
    expect(
        leaderboardOpen(DateTime(2026, 12, 10, 9, 0), preview: true), isTrue);
    final board = buildBoard(5, 80);
    expect(board.first.team, 5);
    expect(board.first.score, 80);
    expect(board.first.example, isFalse);
  });

  test('a team can unlock a stop, score, and keep it after reload', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final play = PlayController(random: Random(2));
    await play.setProfile('陳小明', '香港中學');
    await play.joinTeam(5);
    await play.setRole('photo');
    await play.addGroupPhoto(5, Uint8List.fromList(const <int>[9, 9, 9]));
    expect(play.session.work(5).groupPhoto, isFalse);
    expect(play.event.team(5).station(5).status, PhotoCheck.pending);
    await play.judgePhoto(team: 5, order: 5, correct: false);
    expect(play.session.work(5).groupPhoto, isFalse);
    await play.addGroupPhoto(5, Uint8List.fromList(const <int>[1, 2, 3]));
    expect(play.event.team(5).station(5).status, PhotoCheck.pending);
    await play.judgePhoto(team: 5, order: 5, correct: true);
    expect(play.session.work(5).groupPhoto, isTrue);
    expect(play.session.work(5).raised, isFalse);
    await play.addMissionPhoto(5, Uint8List(0));
    await play.completeStop(5);
    await play.completeStop(6);
    await play.addGroupPhoto(8, Uint8List.fromList(const <int>[4, 5, 6]));
    await play.judgePhoto(team: 5, order: 8, correct: true);
    expect(play.session.secretReleased, isTrue);
    expect(play.session.work(8).raised, isTrue);
    expect(play.session.missionScore, 5);

    final again = PlayController();
    await again.load();
    expect(again.session.playerName, '陳小明');
    expect(again.session.completedOrders, <int>[5, 6]);
    expect(again.session.work(8).raised, isTrue);
  });
}
