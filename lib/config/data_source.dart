/// 資料來源預設值。AppBar 開關可以喺今次執行期間改，唔使改呢度。
class DataSourceConfig {
  /// false：載入 assets/mock/hk_island_route.json。
  /// true：聽 Firestore collection `caches`。
  static const bool useFirebaseByDefault = false;
}
