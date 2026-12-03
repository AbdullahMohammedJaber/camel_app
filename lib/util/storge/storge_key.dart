class StorageKeys {
  static const String isLoggedIn = 'is_logged_in';
  static const String userData = 'user_data';

  static String featurePlans(int featureType) => 'feature_plans_$featureType';
}
