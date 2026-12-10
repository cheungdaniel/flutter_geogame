import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/services/location_service.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class GpsMapScreen extends StatefulWidget {
  const GpsMapScreen({super.key});

  @override
  State<GpsMapScreen> createState() => _GpsMapScreenState();
}

class _GpsMapScreenState extends State<GpsMapScreen> {
  final LocationService _location = LocationService();
  bool _live = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) {
      return;
    }
    await _location.start(
      onFix: (
          {required double latitude,
          required double longitude,
          double? accuracyMeters}) {
        if (!mounted) {
          return;
        }
        PlayScope.of(context).onLocation(latitude, longitude);
        setState(() => _live = true);
      },
      onProblem: ({required bool denied, required bool serviceOff}) {},
    );
  }

  @override
  void dispose() {
    _location.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final here = stopByOrder(play.session.currentOrder);
    final myLat = play.latitude ?? here.latitude;
    final myLon = play.longitude ?? here.longitude;
    final mineIsExample = !_live;
    final markers = <Marker>[
      for (final stop in kTramStops)
        Marker(
          point: LatLng(stop.latitude, stop.longitude),
          width: 40,
          height: 40,
          child: _Pin(label: '${stop.order}', fill: const Color(0xFFF58FB8)),
        ),
      Marker(
        point: LatLng(myLat, myLon),
        width: 22,
        height: 22,
        child: const _Pin(label: '', fill: Color(0xFF5B8FD6), small: true),
      ),
      for (final sample in _samples)
        Marker(
          point: LatLng(sample.lat, sample.lon),
          width: 28,
          height: 28,
          child: _Pin(
              label: '${sample.team}',
              fill: const Color(0xFF8EC5F0),
              small: true),
        ),
    ];
    return PastelScaffold(
      title: '隊伍 GPS',
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              mineIsExample
                  ? '我哋嘅針係示例定位。其他隊都係示例，唔係即時跨電話。'
                  : '我哋嘅針係而家嘅 GPS。其他隊仍然係示例。',
              style: HuntStyle.caption,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: const LatLng(22.2842, 114.1558),
                    initialZoom: 14.2,
                  ),
                  children: <Widget>[
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.geogame.cityhunt',
                    ),
                    MarkerLayer(markers: markers),
                    const SimpleAttributionWidget(
                        source: Text('OpenStreetMap')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.fill, this.small = false});

  final String label;
  final Color fill;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(label,
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: small ? 11 : 12,
              color: Colors.white)),
    );
  }
}

class _Sample {
  const _Sample(this.team, this.lat, this.lon);
  final int team;
  final double lat;
  final double lon;
}

const List<_Sample> _samples = <_Sample>[
  _Sample(1, 22.2874, 114.1512),
  _Sample(2, 22.2859, 114.1534),
  _Sample(3, 22.2836, 114.1564),
  _Sample(4, 22.2812, 114.1589),
  _Sample(6, 22.2799, 114.1608),
];
