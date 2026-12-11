import 'package:material_ui/material_ui.dart';

class HuntStyle {
  static const Color ink = Color(0xFF2C3142);
  static const Color inkSoft = Color(0xFF5C6478);
  static const Color mist = Color(0xFFF7F1F6);
  static const Color pink = Color(0xFFF4A4C4);
  static const Color pinkDeep = Color(0xFFD56B96);
  static const Color blue = Color(0xFF8EC5F0);
  static const Color blueDeep = Color(0xFF5B8FD6);
  static const Color card = Color(0xB8FFFFFF);
  static const Color cardBorder = Color(0xE6FFFFFF);
  static const Color disabledFill = Color(0xFFE6E1E8);
  static const Color disabledInk = Color(0xFF8E8794);
  static const Color danger = Color(0xFFB4234A);

  static const double radius = 28;
  static const double pageMaxWidth = 390;
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(20, 8, 20, 24);
  static const EdgeInsets buttonPadding =
      EdgeInsets.symmetric(horizontal: 24, vertical: 16);
  static const Size buttonMinSize = Size(220, 54);

  static const LinearGradient background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFFFDE7F0),
      Color(0xFFF6F0FF),
      Color(0xFFE6F3FF),
      Color(0xFFFFF1E8),
    ],
    stops: <double>[0, 0.38, 0.72, 1],
  );

  static const LinearGradient cta = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[Color(0xFFF58FB8), Color(0xFF9A8CF0), Color(0xFF7FB2F5)],
  );

  /// Bundled Droid Sans Fallback. HuntSans no longer maps CJK outlines,
  /// because several of those outlines painted as empty boxes.
  static const List<String> fontFallback = <String>['HuntFallback'];

  static const TextStyle title = TextStyle(
    fontSize: 32,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: ink,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 22,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: ink,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: ink,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: inkSoft,
  );
}
