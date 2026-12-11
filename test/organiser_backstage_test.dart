import 'dart:typed_data';

import 'package:image/image.dart' as im;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/screens/organiser/photo_check_screen.dart';
import 'package:flutter_geogame/screens/organiser/time_screen.dart';
import 'package:flutter_geogame/screens/stop_screen.dart';
import 'package:flutter_geogame/services/photo_compare.dart';
import 'package:flutter_geogame/state/play_controller.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_geogame/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('organiser code stays off the participant copy', () {
    expect(organiserCodeOk('1645'), isTrue);
    expect(organiserCodeOk(' 1645 '), isTrue);
    expect(organiserCodeOk('0000'), isFalse);
  });

  test('photo bytes suggest same, different, or unknown', () async {
    final pink = _solid(0xFFF4A4C4);
    final pinkAgain = _solid(0xFFF6A8C8);
    final blue = _solid(0xFF8EC5F0);
    expect(suggestPhotoMatch(pink, pink).suggestion, PhotoSuggestion.same);
    expect(suggestPhotoMatch(pink, pinkAgain).suggestion, PhotoSuggestion.same);
    expect(
      suggestPhotoMatch(pink, blue).suggestion,
      PhotoSuggestion.different,
    );
    expect(
      suggestPhotoMatch(pink, Uint8List(0)).suggestion,
      PhotoSuggestion.unknown,
    );
  });

  test('clock, scores, secret clash, and reset stay on this phone', () async {
    final play = PlayController();
    expect(play.event.phase, EventPhase.idle);
    expect(play.huntActionsOpen, isFalse);
    expect(play.boardVisible(DateTime(2026, 12, 10, 9)), isFalse);
    await play.startEvent();
    expect(play.huntActionsOpen, isTrue);
    await play.pauseEvent();
    expect(play.huntActionsOpen, isFalse);
    await play.startEvent();
    await play.releaseLeaderboard();
    expect(play.boardVisible(DateTime(2026, 12, 10, 9)), isTrue);
    await play.markCentreReturn();
    expect(play.event.centreReturned, isTrue);

    await play.joinTeam(5);
    await play.submitPresentation(themes: 1, interviews: false);
    expect(play.teamTotal(5), 5);
    await play.setPresentationPoints(5, 15);
    await play.adjustScore(5, -1);
    await play.adjustScore(2, 10);
    expect(play.teamTotal(5), 14);
    expect(play.teamTotal(2), 10);
    expect(play.boardRows().first.team, 5);

    await play.completeStop(1);
    await play.completeStop(2);
    await play.addGroupPhoto(8, Uint8List.fromList(const <int>[3, 3, 3, 3]));
    await play.addMissionPhoto(8, Uint8List(0));
    await play.judgePhoto(team: 5, order: 8, correct: true);
    expect(play.session.work(8).score.points, greaterThan(0));
    await play.setSecretShot(2, 8, true);
    expect(play.event.cancelledFor(5, 8), isTrue);
    expect(play.session.work(8).score.points, 0);
    expect(play.event.clashes().single.order, 8);
    await play.setSecretShot(2, 8, false);
    expect(play.session.work(8).score.points, greaterThan(0));

    await play.setOrganiserPhoto(
        5, Uint8List.fromList(const <int>[8, 8, 8, 8]));
    await play.resetRun();
    expect(play.session.teamNumber, isNull);
    expect(play.event.phase, EventPhase.idle);
    expect(play.event.leaderboardReleased, isFalse);
    expect(play.event.team(5).station(8).status, PhotoCheck.none);
    expect(play.event.organiserPhotos[5], isNotNull);
    expect(play.event.isSecret(8), isTrue);
  });

  testWidgets('wrong code stays out and the right code opens photo check',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CityHuntApp());
    await tester.pumpAndSettle();
    expect(find.text('1645'), findsNothing);
    await tester.scrollUntilVisible(find.text('主辦人員'), 120);
    await tester.tap(find.text('主辦人員'));
    await tester.pumpAndSettle();
    expect(find.text('返回'), findsNothing);
    expect(find.byTooltip('返回'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('organiser-code')), '0000');
    await tester.tap(find.text('進入'));
    await tester.pumpAndSettle();
    expect(find.text('密碼唔正確'), findsOneWidget);
    expect(find.text('對住主辦相，睇隊伍交嚟嘅全隊相。正確先解鎖該站任務。'), findsNothing);

    await tester.enterText(find.byKey(const Key('organiser-code')), '1645');
    await tester.tap(find.text('進入'));
    await tester.pumpAndSettle();
    expect(find.text('相片核對'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('正確'), 200);
    expect(find.text('正確'), findsOneWidget);
    expect(find.text('唔正確'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('活動時間'), 200);
    await tester.tap(find.text('活動時間'));
    await tester.pumpAndSettle();
    expect(find.text('開始活動'), findsOneWidget);
    expect(find.text('發佈實時分數榜'), findsOneWidget);
    expect(find.text('標記 16:30 返回中心'), findsOneWidget);
    expect(find.byTooltip('返回'), findsOneWidget);
  });

  testWidgets('a rejected photo stays locked and a correct one opens missions',
      (WidgetTester tester) async {
    final play = PlayController();
    await play.joinTeam(5);
    await play.startEvent();
    await play.addGroupPhoto(
        5, Uint8List.fromList(const <int>[1, 2, 3, 4, 5, 6, 7, 8]));
    await tester.pumpWidget(_hosted(play, const StopScreen(order: 5)));
    await tester.pumpAndSettle();
    expect(find.text('等主辦核對'), findsOneWidget);
    expect(find.text('拍攝師'), findsNothing);

    await play.judgePhoto(team: 5, order: 5, correct: false);
    await tester.pump();
    expect(find.text('呢張相唔正確'), findsOneWidget);
    expect(find.text('拍攝師'), findsNothing);
    expect(find.text('再影全隊相'), findsOneWidget);

    await play.addGroupPhoto(
        5, Uint8List.fromList(const <int>[8, 7, 6, 5, 4, 3, 2, 1]));
    await tester.pump();
    expect(find.text('等主辦核對'), findsOneWidget);

    await play.judgePhoto(team: 5, order: 5, correct: true);
    await tester.pump();
    expect(find.text('拍攝師'), findsOneWidget);
    expect(find.text('資料搜集'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    expect(find.text('PR'), findsOneWidget);
    expect(find.text('財務・統計'), findsOneWidget);
  });

  testWidgets('the station stays shut until the organiser starts',
      (WidgetTester tester) async {
    final play = PlayController();
    await play.joinTeam(5);
    await tester.pumpWidget(_hosted(play, const StopScreen(order: 5)));
    await tester.pumpAndSettle();
    expect(find.text('主辦未開始活動'), findsOneWidget);
    final button = tester.widget<HuntPrimaryButton>(
      find.widgetWithText(HuntPrimaryButton, '影全隊相'),
    );
    expect(button.onPressed, isNull);

    await play.startEvent();
    await tester.pump();
    expect(
      tester
          .widget<HuntPrimaryButton>(
            find.widgetWithText(HuntPrimaryButton, '影全隊相'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
      'photo check shows both pictures and keeps the organiser decision',
      (WidgetTester tester) async {
    final play = PlayController();
    play.organiserUnlocked = true;
    await play.joinTeam(2);
    await play.startEvent();
    final reference = _solid(0xFFF4A4C4);
    final submitted = _solid(0xFF8EC5F0);
    await play.setOrganiserPhoto(6, reference);
    await play.addGroupPhoto(6, submitted);
    await tester.pumpWidget(_hosted(play, const PhotoCheckScreen()));
    await _show(tester);
    expect(find.text('主辦相'), findsOneWidget);
    expect(find.text('隊伍交相'), findsOneWidget);
    expect(find.textContaining('建議：唔似'), findsOneWidget);
    expect(find.textContaining('以你嘅決定為準'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('正確'), 200);
    await tester.tap(find.widgetWithText(HuntPrimaryButton, '正確'));
    await _show(tester);
    expect(play.session.work(6).groupPhoto, isTrue);

    await tester.pumpWidget(_hosted(play, const OrganiserTimeScreen()));
    await _show(tester);
    await tester.tap(find.text('暫停活動'));
    await _show(tester);
    expect(play.event.paused, isTrue);
    expect(find.text('繼續活動'), findsOneWidget);
  });
}

Future<void> _show(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Widget _hosted(PlayController play, Widget child) {
  return PlayScope(
    controller: play,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: HuntStyle.pink),
      ),
      home: child,
    ),
  );
}

Uint8List _solid(int argb) {
  final picture = im.Image(width: 16, height: 16);
  im.fill(
    picture,
    color: im.ColorUint8.rgba(
      (argb >> 16) & 0xFF,
      (argb >> 8) & 0xFF,
      argb & 0xFF,
      0xFF,
    ),
  );
  return Uint8List.fromList(im.encodePng(picture));
}
