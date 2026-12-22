import 'package:flutter/foundation.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/storge/storge.dart';
import 'package:camel_market/util/storge/storge_key.dart';

/// The supported countries and the country the app works in.
///
/// The list comes from `Auth/GetCountries` (never hard-coded: the backend
/// can change countries and rates). The last answer is cached, so the list
/// is there at once on the next launch; [Country.kuwait] is the fallback
/// before the first answer.
///
/// The current country is the logged-in user's (`countryId` from Login /
/// VerifyOtp / RefreshToken, it never changes), otherwise the guest's
/// choice, otherwise Kuwait.
class CountryService {
  CountryService._();
  static final CountryService instance = CountryService._();

  final ValueNotifier<List<Country>> countries = ValueNotifier(_readCache());

  Future<List<Country>>? _loading;

  /// Fetches the list (once at a time). Keeps the cached list on failure.
  Future<List<Country>> load({bool force = false}) {
    if (!force && _loaded) return Future.value(countries.value);
    return _loading ??= _fetch().whenComplete(() => _loading = null);
  }

  bool _loaded = false;

  Future<List<Country>> _fetch() async {
    try {
      final result = await UserCaseState().authUserCase.callGetCountries();
      final list = result.data;
      if (result.isSuccess && list != null && list.isNotEmpty) {
        _loaded = true;
        countries.value = list;
        await AppStorage.write(
          StorageKeys.countries,
          list.map((country) => country.toJson()).toList(),
        );
      }
    } catch (e) {
      debugPrint('GetCountries failed: $e');
    }
    return countries.value;
  }

  /// The country with [id]; Kuwait (or the first one) when it is unknown.
  Country byId(int? id) {
    final list = countries.value;
    for (final country in list) {
      if (country.id == id) return country;
    }
    for (final country in list) {
      if (country.isKuwait) return country;
    }
    return list.isNotEmpty ? list.first : Country.kuwait;
  }

  /// The guest's chosen country id (Kuwait by default).
  int get guestCountryId {
    final value = AppStorage.read(StorageKeys.guestCountryId);
    if (value is int) return value;
    return int.tryParse('$value') ?? Country.kuwaitId;
  }

  /// False until a guest picks a country (first launch).
  bool get hasGuestCountry => AppStorage.hasData(StorageKeys.guestCountryId);

  Future<void> setGuestCountry(int id) async {
    await AppStorage.write(StorageKeys.guestCountryId, id);
    browsingRevision.value++;
  }

  /// The logged-in user's country, null for guests and for sessions from
  /// before multi-country support (until their first token refresh).
  int? get userCountryId {
    if (!HelperAuth().getLogin()) return null;
    return HelperAuth().getUser()?.data?.countryId;
  }

  /// The country the app works in right now (the user's own one).
  Country get current => byId(userCountryId ?? guestCountryId);

  // ---------------------------------------------------------------------------
  // Browsing another country
  // ---------------------------------------------------------------------------

  /// Bumped whenever [browsing] may have changed; lists listen to it.
  final ValueNotifier<int> browsingRevision = ValueNotifier(0);

  /// Rebuild on a new country list or a new browsing country.
  Listenable get browsingListenable =>
      Listenable.merge([countries, browsingRevision]);

  /// Set when a logged-in user browses another country (this session only).
  int? _browsingOverride;

  /// The country whose ads, auctions, lives and stores the lists show.
  Country get browsing => byId(_browsingOverride ?? current.id);

  bool get isBrowsingOtherCountry => browsing.id != current.id;

  /// From the home country chip. A guest's choice becomes their country;
  /// a user only browses (their own country never changes).
  Future<void> browse(Country country) async {
    if (!HelperAuth().getLogin()) {
      _browsingOverride = null;
      await setGuestCountry(country.id);
      return;
    }
    _browsingOverride = country.id == current.id ? null : country.id;
    browsingRevision.value++;
  }

  /// Back to the user's own country (login, logout, the banner's button).
  void resetBrowsing() {
    if (_browsingOverride == null) return;
    _browsingOverride = null;
    browsingRevision.value++;
  }

  /// Adds `countryId` to a public list query (GetProducts, GetAuctions,
  /// GetLives, GetStores). Left out when the query is one owner's list
  /// (`UserId`): a store's page shows that store, whatever its country.
  Map<String, dynamic> withBrowsingCountry(Map<String, dynamic>? query) {
    final result = <String, dynamic>{...?query};
    final ownerList = result.keys.any((key) => key.toLowerCase() == 'userid');
    final hasCountry = result.keys.any(
      (key) => key.toLowerCase() == 'countryid',
    );
    if (!ownerList && !hasCountry) result['countryId'] = browsing.id;
    return result;
  }

  // ---------------------------------------------------------------------------
  // Prices
  // ---------------------------------------------------------------------------

  /// Prices are stored and paid in KWD. For a user whose country uses
  /// another currency: `≈ 1,830 ر.س` (`KWD × rateFromKwd`); otherwise null.
  String? approxPrice(dynamic kwd) {
    final amount = kwd is num ? kwd : num.tryParse('${kwd ?? ''}');
    if (amount == null || amount <= 0) return null;
    final country = current;
    if (country.currencyCode.toUpperCase() == 'KWD' ||
        country.rateFromKwd <= 0) {
      return null;
    }
    final value = amount * country.rateFromKwd;
    final symbol =
        country.currencySymbolAr.isNotEmpty
            ? country.currencySymbolAr
            : country.currencyCode;
    // The number is isolated left to right inside the RTL line.
    return '≈ \u2066${formatAmount(value)}\u2069 $symbol';
  }

  /// 1830 → `1,830`; 12.5 → `12.5`; whole numbers from 100 up.
  static String formatAmount(num value) {
    final fixed =
        value >= 100
            ? value.round().toString()
            : value
                .toStringAsFixed(2)
                .replaceFirst(RegExp(r'\.?0+$'), '');
    final parts = fixed.split('.');
    final digits = parts.first;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return parts.length > 1 ? '$buffer.${parts[1]}' : buffer.toString();
  }

  static List<Country> _readCache() {
    try {
      final cached = AppStorage.read(StorageKeys.countries);
      final list = Country.listFromPayload(cached);
      if (list.isNotEmpty) return list;
    } catch (_) {}
    return const [Country.kuwait];
  }
}
