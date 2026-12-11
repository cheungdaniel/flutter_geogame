import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/screens/board_screen.dart';
import 'package:flutter_geogame/screens/organiser/organiser_gate.dart';
import 'package:flutter_geogame/screens/organiser/photo_check_screen.dart';
import 'package:flutter_geogame/screens/organiser/reference_screen.dart';
import 'package:flutter_geogame/screens/organiser/reset_screen.dart';
import 'package:flutter_geogame/screens/organiser/scores_screen.dart';
import 'package:flutter_geogame/screens/organiser/secrets_screen.dart';
import 'package:flutter_geogame/screens/organiser/team_map_screen.dart';
import 'package:flutter_geogame/screens/organiser/time_screen.dart';
import 'package:flutter_geogame/screens/captain_screen.dart';
import 'package:flutter_geogame/screens/dice_screen.dart';
import 'package:flutter_geogame/screens/gps_map_screen.dart';
import 'package:flutter_geogame/screens/intro_screen.dart';
import 'package:flutter_geogame/screens/register_screen.dart';
import 'package:flutter_geogame/screens/roles_screen.dart';
import 'package:flutter_geogame/screens/route_screen.dart';
import 'package:flutter_geogame/screens/start_screen.dart';
import 'package:flutter_geogame/screens/stop_screen.dart';
import 'package:flutter_geogame/screens/team_draw_screen.dart';
import 'package:flutter_geogame/state/play_controller.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CityHuntApp());
}

class CityHuntApp extends StatefulWidget {
  const CityHuntApp({super.key});

  @override
  State<CityHuntApp> createState() => _CityHuntAppState();
}

class _CityHuntAppState extends State<CityHuntApp> {
  late final PlayController _play = PlayController();

  @override
  void initState() {
    super.initState();
    _play.load();
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PlayScope(
      controller: _play,
      child: MaterialApp(
        title: '港島城市定向',
        debugShowCheckedModeBanner: false,
        locale: const Locale.fromSubtags(
            languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK'),
        supportedLocales: const <Locale>[
          Locale.fromSubtags(
              languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK'),
          Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
          Locale('zh'),
        ],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: HuntStyle.pink),
          scaffoldBackgroundColor: HuntStyle.mist,
          fontFamily: 'HuntSans',
          fontFamilyFallback: HuntStyle.fontFallback,
        ),
        initialRoute: '/',
        routes: <String, WidgetBuilder>{
          '/': (_) => const StartScreen(),
          '/organiser': (_) => const OrganiserGuard(child: PhotoCheckScreen()),
          '/organiser/time': (_) =>
              const OrganiserGuard(child: OrganiserTimeScreen()),
          '/organiser/references': (_) =>
              const OrganiserGuard(child: OrganiserReferenceScreen()),
          '/organiser/scores': (_) =>
              const OrganiserGuard(child: OrganiserScoresScreen()),
          '/organiser/secrets': (_) =>
              const OrganiserGuard(child: OrganiserSecretsScreen()),
          '/organiser/map': (_) =>
              const OrganiserGuard(child: OrganiserMapScreen()),
          '/organiser/reset': (_) =>
              const OrganiserGuard(child: OrganiserResetScreen()),
          '/register': (_) => const RegisterScreen(),
          '/team': (_) => const TeamDrawScreen(),
          '/captain': (_) => const CaptainScreen(),
          '/roles': (_) => const RolesScreen(),
          '/intro': (_) => const IntroScreen(),
          '/route': (_) => const RouteScreen(),
          '/map': (_) => const GpsMapScreen(),
          '/board': (_) => const BoardScreen(),
          '/present': (_) => const PresentScreen(),
          '/final': (_) => const FinalScreen(),
        },
        onGenerateRoute: (settings) {
          final name = settings.name;
          if (name == '/stop') {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => StopScreen(order: settings.arguments as int),
            );
          }
          if (name == '/dice') {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => DiceScreen(fromOrder: settings.arguments as int),
            );
          }
          if (name == '/pick') {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) =>
                  PickScreen(landing: settings.arguments as DiceLanding),
            );
          }
          if (name == '/tram') {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => TramScreen(fromOrder: settings.arguments as int),
            );
          }
          return null;
        },
      ),
    );
  }
}
