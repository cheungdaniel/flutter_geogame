import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/screens/captain_screen.dart';
import 'package:flutter_geogame/screens/hunt_screen.dart';
import 'package:flutter_geogame/screens/register_screen.dart';
import 'package:flutter_geogame/screens/results_screen.dart';
import 'package:flutter_geogame/screens/roles_screen.dart';
import 'package:flutter_geogame/screens/start_screen.dart';
import 'package:flutter_geogame/screens/team_draw_screen.dart';
import 'package:flutter_geogame/services/route_repository.dart';
import 'package:flutter_geogame/services/session_store.dart';
import 'package:flutter_geogame/state/hunt_controller.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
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
  late final HuntController _hunt = HuntController(store: PrefsSessionStore());

  @override
  void initState() {
    super.initState();
    _hunt.bootstrap(const RouteRepository().load);
  }

  @override
  void dispose() {
    _hunt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HuntScope(
      controller: _hunt,
      child: MaterialApp(
        title: HuntCopy.appTitle,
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
        ),
        initialRoute: '/',
        routes: <String, WidgetBuilder>{
          '/': (_) => const StartScreen(),
          '/register': (_) => const RegisterScreen(),
          '/team': (_) => const TeamDrawScreen(),
          '/captain': (_) => const CaptainScreen(),
          '/roles': (_) => const RolesScreen(),
          '/hunt': (_) => const HuntScreen(),
          '/results': (_) => const ResultsScreen(),
        },
      ),
    );
  }
}
