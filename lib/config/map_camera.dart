/// Default camera from the earlier Central mock-route work.
/// The city-hunt map uses the route file's own camera instead.
class MapCamera {
  final double latitude;
  final double longitude;
  final double zoom;

  const MapCamera(this.latitude, this.longitude, this.zoom);
}

const MapCamera kInitialCameraPosition = MapCamera(22.2819, 114.1581, 14.5);
