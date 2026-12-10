import 'dart:math' as math;

const double earthRadiusMeters = 6371000;

double distanceMeters({
  required double lat1,
  required double lon1,
  required double lat2,
  required double lon2,
}) {
  final p1 = lat1 * math.pi / 180.0;
  final p2 = lat2 * math.pi / 180.0;
  final dPhi = (lat2 - lat1) * math.pi / 180.0;
  final dLambda = (lon2 - lon1) * math.pi / 180.0;
  final a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
      math.cos(p1) *
          math.cos(p2) *
          math.sin(dLambda / 2) *
          math.sin(dLambda / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusMeters * c;
}

/// Unlock when the raw distance is inside the radius, or when the
/// rounded metre count shown to the player is already inside it.
bool isWithinUnlockRadius(double meters, int radiusMeters) {
  return meters <= radiusMeters || meters.round() <= radiusMeters;
}
