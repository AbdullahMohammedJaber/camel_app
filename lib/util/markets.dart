import 'package:flutter/foundation.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';

/// The three sister markets (Sheep, Horses, Camel). Each app lists the other
/// two in its profile ("other markets"); tapping one opens its website.
enum Market {
  sheep(
    name: AppStrings.marketSheepName,
    link: AppStrings.marketSheepLink,
    logo: AppAssets.marketSheepLogo,
    websiteUrl: 'https://sheep.market',
  ),
  horse(
    name: AppStrings.marketHorseName,
    link: AppStrings.marketHorseLink,
    logo: AppAssets.marketHorseLogo,
    websiteUrl: 'https://horses.market',
  ),
  camel(
    name: AppStrings.marketCamelName,
    link: AppStrings.marketCamelLink,
    logo: AppAssets.marketCamelLogo,
    websiteUrl: 'https://camel.market',
  );

  const Market({
    required this.name,
    required this.link,
    required this.logo,
    required this.websiteUrl,
  });

  final String name;

  /// Shown under the name: [websiteUrl] without the scheme.
  final String link;
  final String logo;

  /// Opened in the browser when the market is tapped.
  final String websiteUrl;

  /// This app. The only line that differs between the three apps.
  static const Market current = Market.camel;

  /// The markets to show in this app: all but [current].
  static List<Market> get others =>
      values.where((market) => market != current).toList();

  /// Opens the market's website in the browser.
  Future<void> open() async {
    try {
      await launchUrl(
        Uri.parse(websiteUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (error) {
      debugPrint('Market: cannot open $websiteUrl: $error');
    }
  }
}
