import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as im;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/main.dart';
import 'package:flutter_geogame/screens/organiser/photo_check_screen.dart';
import 'package:flutter_geogame/screens/organiser/reference_screen.dart';
import 'package:flutter_geogame/screens/organiser/reset_screen.dart';
import 'package:flutter_geogame/screens/organiser/scores_screen.dart';
import 'package:flutter_geogame/screens/organiser/secrets_screen.dart';
import 'package:flutter_geogame/screens/organiser/team_map_screen.dart';
import 'package:flutter_geogame/screens/organiser/time_screen.dart';
import 'package:flutter_geogame/screens/stop_screen.dart';
import 'package:flutter_geogame/state/play_controller.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('writes 390x844 backstage screenshots',
      (WidgetTester tester) async {
    final dir = Platform.environment['HUNT_SHOTS'];
    if (dir == null || dir.isEmpty) {
      return;
    }
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Directory(dir).createSync(recursive: true);
    _mark(dir, 'before-fonts');
    await _loadFallback(tester);
    _mark(dir, 'entered');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _mark(dir, 'sized');
    await tester.pumpWidget(_frame(const CityHuntApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    _mark(dir, 'scroll-gate');
    await tester.scrollUntilVisible(find.text('主辦人員'), 80);
    await tester.tap(find.text('主辦人員'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    _mark(dir, 'shoot-gate');
    await _shoot(tester, dir, 'backstage_gate');
    _mark(dir, 'gate-done');

    final play = PlayController();
    play.organiserUnlocked = true;
    await play.joinTeam(5);
    await play.setRole('photo');
    await play.startEvent();
    final reference = _solid(0xFFF4A4C4);
    final submitted = _solid(0xFFF6A8C8);
    final harbour = _solid(0xFF8EC5F0);
    await play.setOrganiserPhoto(1, harbour);
    await play.setOrganiserPhoto(5, reference);
    await play.addGroupPhoto(5, submitted);
    await play.adjustScore(5, 5);
    await play.adjustScore(2, -5);
    await play.setPresentationPoints(5, 15);
    await play.setPresentationPoints(3, 10);
    await play.setSecretShot(5, 8, true);
    await play.setSecretShot(2, 8, true);
    play.event.team(5).latitude = 22.28485;
    play.event.team(5).longitude = 114.15535;
    play.event.team(2).latitude = 22.2879;
    play.event.team(2).longitude = 114.1512;
    play.onLocation(22.2849, 114.1554);

    await _page(
        tester, play, const PhotoCheckScreen(), dir, 'backstage_photo_check');
    await _page(
        tester, play, const OrganiserTimeScreen(), dir, 'backstage_time');
    await _page(
      tester,
      play,
      const OrganiserReferenceScreen(),
      dir,
      'backstage_reference_photos',
    );
    await _page(
        tester, play, const OrganiserScoresScreen(), dir, 'backstage_scores');
    await _page(
        tester, play, const OrganiserSecretsScreen(), dir, 'backstage_secrets');
    await _page(tester, play, const OrganiserMapScreen(), dir, 'backstage_map');
    await _page(
        tester, play, const OrganiserResetScreen(), dir, 'backstage_reset');
    await _page(tester, play, const StopScreen(order: 5), dir,
        'participant_photo_waiting');

    await play.judgePhoto(team: 5, order: 5, correct: true);
    await _page(
      tester,
      play,
      const StopScreen(order: 5),
      dir,
      'participant_missions_unlocked',
    );
  });
}

Future<void> _page(
  WidgetTester tester,
  PlayController play,
  Widget child,
  String dir,
  String name,
) async {
  await tester.pumpWidget(
    _frame(
      PlayScope(controller: play, child: child),
    ),
  );
  _mark(dir, 'page-$name');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 800));
  await _shoot(tester, dir, name);
  _mark(dir, 'shot-$name');
}

Future<void> _loadFallback(WidgetTester tester) async {
  // Widget tests pass --disable-asset-fonts and point fontconfig at a
  // directory with no Chinese faces, so load one explicitly. The phone
  // build does not do this: it uses the bundled face plus the system font.
  final sans = File('assets/fonts/HuntSans-Regular.ttf').readAsBytesSync();
  final fallback = File(
    '/usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf',
  ).readAsBytesSync();
  final icons = File(
    'build/unit_test_assets/fonts/MaterialIcons-Regular.otf',
  ).readAsBytesSync();
  final sansLoader = FontLoader('HuntSans')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(sans)));
  await tester.runAsync(sansLoader.load);
  final fallbackLoader = FontLoader('HuntFallback')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(fallback)));
  await tester.runAsync(fallbackLoader.load);
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(icons)));
  await tester.runAsync(iconLoader.load);
}

void _mark(String dir, String step) {
  File('$dir/steps.txt').writeAsStringSync('$step\n', mode: FileMode.append);
}

Widget _frame(Widget home) {
  return RepaintBoundary(
    key: const ValueKey<String>('phone-shot'),
    child: MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: HuntStyle.pink),
          fontFamily: 'HuntSans',
          fontFamilyFallback: HuntStyle.fontFallback,
        ),
        home: home,
      ),
    ),
  );
}

Future<void> _shoot(WidgetTester tester, String dir, String name) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final image = (element.widget as Image).image;
      await precacheImage(image, element);
    }
  });
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey<String>('phone-shot')),
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
  if (image == null) {
    fail('no screenshot for $name');
  }
  expect(image.width, 390, reason: name);
  expect(image.height, 844, reason: name);
  final data = await tester
      .runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
  File('$dir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
}

Uint8List _solid(int argb) {
  final picture = im.Image(width: 80, height: 120);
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
