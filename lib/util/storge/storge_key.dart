class StorageKeys {
  static const String isLoggedIn = 'is_logged_in';
  static const String userData = 'user_data';

  /// Country a guest browses (sent as X-Country-Id until login).
  static const String guestCountryId = 'guest_country_id';

  /// Last Auth/GetCountries list, used until the next answer.
  static const String countries = 'countries';

  /// "Later" on the optional update dialog: {version, hours, at}.
  static const String updateSnooze = 'app_update_snooze';

  static String featurePlans(int featureType) => 'feature_plans_$featureType';
}
