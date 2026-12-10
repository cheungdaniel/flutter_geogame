/// A stop from the earlier Central mock list.
///
/// Coordinates are true WGS84: latitude first, longitude second.
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);
}

class Cache {
  String id;
  String icon;
  String description;
  String header;
  bool visible;
  bool found;
  bool isFinal;
  String foundBy;
  String schowFor;
  String code;
  GeoPoint coordinates;

  Cache({
    required this.id,
    required this.icon,
    required this.description,
    required this.header,
    required this.visible,
    required this.found,
    required this.foundBy,
    required this.schowFor,
    required this.code,
    required this.isFinal,
    required this.coordinates,
  });
}
