import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/country/country_service.dart';

class ApiHeaders {
  static Map<String, String> get headers {
    final loggedIn = HelperAuth().getLogin();
    return {
      'Accept': 'application/json',
      'Accept-Language': 'ar',
      'lang': 'ar',
      'Authorization':
          'Bearer ${HelperAuth().getUser()?.data?.accessToken ?? ""}',
      // Guests only: once logged in, the country is inside the token.
      if (!loggedIn)
        'X-Country-Id': CountryService.instance.guestCountryId.toString(),
      // 'fcmToken': getFcmToken() ?? '123',
      // 'device_token': getFcmToken() ?? '123',
      'Content-Type': 'application/json',
      // 'API-KEY': '123456',
      // 'x-shop-id': getMyShopsDetails().id.toString(),
    };
  }
}
