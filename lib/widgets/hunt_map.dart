import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/stage.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class HuntMap extends StatefulWidget {
  const HuntMap({
    super.key,
    required this.stages,
    required this.currentStageId,
    required this.initialLatitude,
    required this.initialLongitude,
    required this.initialZoom,
    this.userLatitude,
    this.userLongitude,
  });

  final List<Stage> stages;
  final String? currentStageId;
  final double initialLatitude;
  final double initialLongitude;
  final double initialZoom;
  final double? userLatitude;
  final double? userLongitude;

  @override
  State<HuntMap> createState() => _HuntMapState();
}

class _HuntMapState extends State<HuntMap> {
  final MapController _controller = MapController();
  bool _ready = false;

  @override
  void didUpdateWidget(HuntMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready || widget.currentStageId == oldWidget.currentStageId) {
      return;
    }
    final current = _current();
    if (current == null) {
      return;
    }
    _controller.move(
        LatLng(current.latitude, current.longitude), widget.initialZoom);
  }

  Stage? _current() {
    for (final stage in widget.stages) {
      if (stage.id == widget.currentStageId) {
        return stage;
      }
    }
    return widget.stages.isEmpty ? null : widget.stages.last;
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[
      for (final stage in widget.stages)
        Marker(
          point: LatLng(stage.latitude, stage.longitude),
          width: stage.id == widget.currentStageId ? 46 : 32,
          height: stage.id == widget.currentStageId ? 46 : 32,
          child: _Pin(
            label: '${stage.order}',
            current: stage.id == widget.currentStageId,
          ),
        ),
    ];
    final userLat = widget.userLatitude;
    final userLon = widget.userLongitude;
    if (userLat != null && userLon != null) {
      markers.add(
        Marker(
          point: LatLng(userLat, userLon),
          width: 22,
          height: 22,
          child: Container(
            decoration: BoxDecoration(
              color: HuntStyle.blueDeep,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(HuntStyle.radius),
      child: Stack(
        children: <Widget>[
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter:
                  LatLng(widget.initialLatitude, widget.initialLongitude),
              initialZoom: widget.initialZoom,
              onMapReady: () => _ready = true,
            ),
            children: <Widget>[
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.geogame.cityhunt',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          const Positioned(
            left: 8,
            bottom: 4,
            child: Text(
              '© OpenStreetMap',
              style: TextStyle(
                  fontSize: 10,
                  color: HuntStyle.inkSoft,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.current});

  final String label;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: current ? HuntStyle.pinkDeep : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
              color: Color(0x332C3142), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: current ? Colors.white : HuntStyle.ink,
            fontWeight: FontWeight.w700,
            fontSize: current ? 16 : 12,
          ),
        ),
      ),
    );
  }
}

class StageTitle extends StatelessWidget {
  const StageTitle({super.key, required this.stage});

  final Stage stage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(stage.title, style: HuntStyle.headline),
        if (stage.address.isNotEmpty) ...<Widget>[
          const SizedBox(height: 4),
          Text(stage.address, style: HuntStyle.caption),
        ],
        const SizedBox(height: 4),
        Text(HuntCopy.points(stage.points), style: HuntStyle.caption),
      ],
    );
  }
}
