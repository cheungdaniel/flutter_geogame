import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';

class HuntTeam {
  final int number;
  final String name;
  final Color color;

  const HuntTeam({
    required this.number,
    required this.name,
    required this.color,
  });

  static const List<Color> palette = <Color>[
    Color(0xFFF4A4C4),
    Color(0xFF8EC5F0),
    Color(0xFF8ED9C4),
    Color(0xFFC6B6F2),
    Color(0xFFF6C1A6),
    Color(0xFFF3E0A0),
    Color(0xFFF0A0B4),
    Color(0xFF9AD4E0),
  ];

  static List<HuntTeam> all({int? count}) {
    final size = count ?? kTeamCount;
    return List<HuntTeam>.generate(size, (index) {
      final number = index + 1;
      return HuntTeam(
        number: number,
        name: '第${zhCount(number)}隊',
        color: palette[index % palette.length],
      );
    });
  }

  static HuntTeam? byNumber(int? number) {
    if (number == null || number < 1 || number > kTeamCount) {
      return null;
    }
    return all()[number - 1];
  }
}

String zhCount(int n) {
  const digits = <String>['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
  if (n <= 0) {
    return '$n';
  }
  if (n < 10) {
    return digits[n];
  }
  if (n == 10) {
    return '十';
  }
  if (n < 20) {
    return '十${digits[n - 10]}';
  }
  if (n < 100) {
    final tens = n ~/ 10;
    final ones = n % 10;
    return '${digits[tens]}十${ones == 0 ? '' : digits[ones]}';
  }
  return '$n';
}
