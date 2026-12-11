class StorageKeys {
  static const String isLoggedIn = 'is_logged_in';
  static const String userData = 'user_data';

  /// "Later" on the optional update dialog: {version, hours, at}.
  static const String updateSnooze = 'app_update_snooze';

  static String featurePlans(int featureType) => 'feature_plans_$featureType';
}
