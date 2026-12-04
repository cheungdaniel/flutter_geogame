import 'package:rxdart/rxdart.dart';
import 'bloc_base.dart';
import 'package:mapbox_gl/mapbox_gl.dart';
import '../models/mapbox.dart';

class MapboxBloc extends BlocBase {
  static final MapboxBloc _mapboxBlocSingleton = new MapboxBloc._internal();
  factory MapboxBloc() {
    return _mapboxBlocSingleton;
  }
  MapboxBloc._internal() {
    _mapboxOptions.compassEnabled = true;
    _mapboxOptions.rotateGesturesEnabled = true;
    _mapboxOptions.scrollGesturesEnabled = true;
    _mapboxOptions.tiltGesturesEnabled = true;
    _mapboxOptions.zoomGesturesEnabled = true;
    _mapboxOptions.myLocationEnabled = true;
  }

  MapboxOptions _mapboxOptions = MapboxOptions(kInitialCameraPosition,
      MyLocationTrackingMode.None, MapboxStyles.MAPBOX_STREETS);

  final _mapboxOptions$ = BehaviorSubject<MapboxOptions>.seeded(MapboxOptions(
      kInitialCameraPosition,
      MyLocationTrackingMode.None,
      MapboxStyles.MAPBOX_STREETS));

  MapboxOptions get mapboxOptions => _mapboxOptions;

  Stream<MapboxOptions> get mapboxOptions$ => _mapboxOptions$.stream;

  set myTrackingMode(MyLocationTrackingMode mode) {
    _mapboxOptions.myLocationTrackingMode = mode;
    _mapboxOptions$.add(_mapboxOptions);
  }

  @override
  void dispose() {
    _mapboxOptions$.distinct();
    super.dispose();
  }
}
