import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:geolocator/geolocator.dart';

typedef LocationFix = void Function({
  required double latitude,
  required double longitude,
  double? accuracyMeters,
});

typedef LocationProblem = void Function({
  required bool denied,
  required bool serviceOff,
});

class LocationService {
  Timer? _timer;
  StreamSubscription<Position>? _subscription;
  bool _running = false;

  Future<void> start({
    required LocationFix onFix,
    required LocationProblem onProblem,
  }) async {
    await stop();
    _running = true;
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!_running) {
      return;
    }
    if (!enabled && !kIsWeb) {
      onProblem(denied: false, serviceOff: true);
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!_running) {
      return;
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      onProblem(denied: true, serviceOff: false);
      return;
    }
    await _readOnce(onFix, onProblem);
    _timer = Timer.periodic(kLocationPollInterval, (_) {
      _readOnce(onFix, onProblem);
    });
    try {
      _subscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 4,
        ),
      ).listen(
        (position) => _emit(position, onFix),
        onError: (Object error) {
          debugPrint('Location stream: $error');
        },
      );
    } catch (error) {
      debugPrint('Location stream unavailable: $error');
    }
  }

  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> _readOnce(LocationFix onFix, LocationProblem onProblem) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (_running) {
        _emit(position, onFix);
      }
    } on PermissionDeniedException {
      if (_running) {
        onProblem(denied: true, serviceOff: false);
      }
    } on LocationServiceDisabledException {
      if (_running) {
        onProblem(denied: false, serviceOff: true);
      }
    } catch (error) {
      debugPrint('Location fix failed: $error');
    }
  }

  void _emit(Position position, LocationFix onFix) {
    onFix(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
    );
  }

  Future<void> stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    await _subscription?.cancel();
    _subscription = null;
  }
}
