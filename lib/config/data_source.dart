/// Kept from the local-route switch.
///
/// The city hunt always reads the bundled route JSON. The 2019
/// Firestore client cannot ship in a browser build opened from a
/// QR code, and this programme does not use a paid backend.
class DataSourceConfig {
  /// false: assets/routes and assets/mock. true was Firestore `caches`.
  static const bool useFirebaseByDefault = false;
}
