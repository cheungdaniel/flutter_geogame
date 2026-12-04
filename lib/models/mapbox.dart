import 'package:mapbox_gl/mapbox_gl.dart';

/// 香港島中環。地圖同 MapboxBloc 共用同一個初始鏡頭。
const CameraPosition kInitialCameraPosition = CameraPosition(
  target: LatLng(22.2819, 114.1581),
  zoom: 14.5,
);

class MapboxOptions {
  MapboxMapController mapController;
  CameraPosition position;
  bool compassEnabled = true;
  CameraTargetBounds cameraTargetBounds = CameraTargetBounds.unbounded;
  MinMaxZoomPreference minMaxZoomPreference = MinMaxZoomPreference.unbounded;
  String styleString = MapboxStyles.MAPBOX_STREETS;
  bool rotateGesturesEnabled = true;
  bool scrollGesturesEnabled = true;
  bool tiltGesturesEnabled = true;
  bool zoomGesturesEnabled = true;
  bool myLocationEnabled = true;
  MyLocationTrackingMode myLocationTrackingMode = MyLocationTrackingMode.None;

  MapboxOptions(this.position, this.myLocationTrackingMode, this.styleString);

  String toString() {
    var posLat = position.target.latitude;
    var posLon = position.target.longitude;
    return 'MapboxOptions{position: $posLat, $posLon}';
  }
}
