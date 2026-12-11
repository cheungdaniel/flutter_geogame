import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/services/location_service.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class OrganiserMapScreen extends StatefulWidget {
  const OrganiserMapScreen({super.key});

  @override
  State<OrganiserMapScreen> createState() => _OrganiserMapScreenState();
}

class _OrganiserMapScreenState extends State<OrganiserMapScreen> {
  final LocationService _location = LocationService();
  String? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) {
      return;
    }
    try {
      await _location.start(
        onFix: (
            {required double latitude,
            required double longitude,
            double? accuracyMeters}) {
          if (!mounted) {
            return;
          }
          PlayScope.of(context).onLocation(latitude, longitude);
          setState(() => _problem = null);
        },
        onProblem: ({required bool denied, required bool serviceOff}) {
          if (!mounted) {
            return;
          }
          setState(() {
            _problem = denied ? '未授權定位，所以未有新位置。' : '定位未開，所以未有新位置。';
          });
        },
      );
    } catch (error) {
      debugPrint('organiser map: $error');
    }
  }

  @override
  void dispose() {
    _location.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final markers = <_TeamMarker>[
      for (var team = 1; team <= kTeamCount; team++)
        if (play.event.team(team).latitude != null &&
            play.event.team(team).longitude != null)
          _TeamMarker(
            team: team,
            latitude: play.event.team(team).latitude!,
            longitude: play.event.team(team).longitude!,
            color: _colors[(team - 1) % _colors.length],
          ),
    ];
    return OrganiserPage(
      title: '隊伍位置',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text(
            '針係呢部機收到嘅 GPS。其他隊要各自部機先有位置，而家未有同步。',
            style: HuntStyle.body,
          ),
          const SizedBox(height: 4),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          if (_problem != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(_problem!, style: HuntStyle.caption),
          ],
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 360,
              width: double.infinity,
              child: CustomPaint(
                painter: _CorridorPainter(markers: markers),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (var team = 1; team <= kTeamCount; team++) _TeamRow(team: team),
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.team});

  final int team;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final run = play.event.team(team);
    final here = play.session.teamNumber == team;
    final placed = run.latitude != null && run.longitude != null;
    final where = placed
        ? '${run.latitude!.toStringAsFixed(5)}, ${run.longitude!.toStringAsFixed(5)}'
        : '未有定位';
    return SoftCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: _colors[(team - 1) % _colors.length],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${teamLabel(team)}${here ? ' · 呢部機' : ''}',
                  style: HuntStyle.body,
                ),
                Text(where, style: HuntStyle.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamMarker {
  const _TeamMarker({
    required this.team,
    required this.latitude,
    required this.longitude,
    required this.color,
  });

  final int team;
  final double latitude;
  final double longitude;
  final Color color;
}

const List<Color> _colors = <Color>[
  Color(0xFFF58FB8),
  Color(0xFF5B8FD6),
  Color(0xFFB08CF0),
  Color(0xFFE59A56),
  Color(0xFF3EAF8A),
  Color(0xFFD56B96),
];

class _CorridorPainter extends CustomPainter {
  const _CorridorPainter({required this.markers});

  final List<_TeamMarker> markers;

  static const double _minLon = 114.1492;
  static const double _maxLon = 114.1632;
  static const double _minLat = 22.2782;
  static const double _maxLat = 22.2894;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFDE7F0), Color(0xFFE7F3FF)],
        ).createShader(rect),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
      Paint()..color = const Color(0x668EC5F0),
    );
    final stops = <Offset>[
      for (final stop in kTramStops)
        _project(size, stop.latitude, stop.longitude),
    ];
    final line = Paint()
      ..color = const Color(0xFFD56B96)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < stops.length - 1; i++) {
      canvas.drawLine(stops[i], stops[i + 1], line);
    }
    for (var i = 0; i < kTramStops.length; i++) {
      canvas.drawCircle(stops[i], 11, Paint()..color = const Color(0xFFF58FB8));
      canvas.drawCircle(
        stops[i],
        11,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _label(canvas, stops[i], '${kTramStops[i].order}', Colors.white, 10);
    }
    _corner(canvas, const Offset(12, 14), '上環');
    _corner(canvas, Offset(size.width - 48, 14), '中環');
    for (final marker in markers) {
      final at = _project(size, marker.latitude, marker.longitude);
      canvas.drawCircle(at + const Offset(1, 2), 13,
          Paint()..color = const Color(0x33000000));
      canvas.drawCircle(at, 13, Paint()..color = marker.color);
      canvas.drawCircle(
        at,
        13,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _label(canvas, at, '${marker.team}', Colors.white, 12);
    }
  }

  Offset _project(Size size, double latitude, double longitude) {
    final x = 28 +
        ((longitude - _minLon) / (_maxLon - _minLon)).clamp(0.0, 1.0) *
            (size.width - 56);
    final y = 36 +
        ((_maxLat - latitude) / (_maxLat - _minLat)).clamp(0.0, 1.0) *
            (size.height - 72);
    return Offset(x, y);
  }

  void _label(Canvas canvas, Offset at, String text, Color color, double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
  }

  void _corner(Canvas canvas, Offset at, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: HuntStyle.inkSoft,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _CorridorPainter oldDelegate) => true;
}
