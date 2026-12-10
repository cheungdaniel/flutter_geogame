class Stage {
  final String id;
  final int order;
  final String title;
  final double latitude;
  final double longitude;
  final int unlockRadiusMeters;
  final String clueText;
  final String passcode;
  final int points;
  final bool isFinal;
  final String address;

  const Stage({
    required this.id,
    required this.order,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.unlockRadiusMeters,
    required this.clueText,
    required this.passcode,
    required this.points,
    required this.isFinal,
    required this.address,
  });

  factory Stage.fromJson(Map<String, dynamic> json,
      {required int fallbackRadius}) {
    final radius = json['unlock_radius_meters'];
    return Stage(
      id: json['id'].toString(),
      order: (json['order'] as num).toInt(),
      title: (json['title'] ?? json['header'] ?? '').toString(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      unlockRadiusMeters: radius is num ? radius.toInt() : fallbackRadius,
      clueText: (json['clue_text'] ?? json['description'] ?? '').toString(),
      passcode: (json['passcode'] ?? json['code'] ?? '').toString().trim(),
      points: json['points'] is num ? (json['points'] as num).toInt() : 0,
      isFinal: json['is_final'] == true,
      address: (json['address'] ?? '').toString(),
    );
  }
}

class HuntRoute {
  final String routeId;
  final String routeName;
  final String description;
  final int defaultUnlockRadiusMeters;
  final double cameraLatitude;
  final double cameraLongitude;
  final double cameraZoom;
  final List<Stage> stages;

  const HuntRoute({
    required this.routeId,
    required this.routeName,
    required this.description,
    required this.defaultUnlockRadiusMeters,
    required this.cameraLatitude,
    required this.cameraLongitude,
    required this.cameraZoom,
    required this.stages,
  });

  int get totalPoints => stages.fold(0, (sum, stage) => sum + stage.points);

  Stage? stageById(String id) {
    for (final stage in stages) {
      if (stage.id == id) {
        return stage;
      }
    }
    return null;
  }

  factory HuntRoute.fromJson(Map<String, dynamic> json) {
    final radius = json['default_unlock_radius_meters'];
    final fallbackRadius = radius is num ? radius.toInt() : 35;
    final camera = json['map_initial_camera'];
    final cameraMap = camera is Map
        ? Map<String, dynamic>.from(camera)
        : const <String, dynamic>{};
    final rows = (json['stages'] as List<dynamic>)
        .map((row) => Stage.fromJson(Map<String, dynamic>.from(row as Map),
            fallbackRadius: fallbackRadius))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return HuntRoute(
      routeId: (json['route_id'] ?? '').toString(),
      routeName: (json['route_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      defaultUnlockRadiusMeters: fallbackRadius,
      cameraLatitude: cameraMap['latitude'] is num
          ? (cameraMap['latitude'] as num).toDouble()
          : rows.first.latitude,
      cameraLongitude: cameraMap['longitude'] is num
          ? (cameraMap['longitude'] as num).toDouble()
          : rows.first.longitude,
      cameraZoom:
          cameraMap['zoom'] is num ? (cameraMap['zoom'] as num).toDouble() : 16,
      stages: rows,
    );
  }
}
