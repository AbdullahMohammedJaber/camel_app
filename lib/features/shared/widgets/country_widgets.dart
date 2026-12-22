import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
import 'package:camel_market/features/auth/widget/country_phone.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/guest_guard.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// A country's flag: Kuwait's is drawn in code, the others are emoji.
class CountryFlag extends StatelessWidget {
  final Country country;
  final double width;

  const CountryFlag({super.key, required this.country, this.width = 26});

  @override
  Widget build(BuildContext context) {
    if (country.isKuwait) return KuwaitFlag(width: width);
    return Text(country.flag, style: TextStyle(fontSize: width * 0.72));
  }
}

/// Flag + country name in a pill (home title bars). With [onTap], an
/// arrow shows that it opens the country list.
class CountryChip extends StatelessWidget {
  final Country country;
  final VoidCallback? onTap;

  const CountryChip({super.key, required this.country, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CountryFlag(country: country, width: 26),
            const SizedBox(width: 8),
            CustomText(
              text: country.nameAr,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            if (onTap != null) ...[
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Colors.grey.shade700,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The browsing-country chip of the customer home: shows [CountryService
/// .browsing] and lets the user pick another country.
class BrowsingCountryChip extends StatelessWidget {
  const BrowsingCountryChip({super.key});

  @override
  Widget build(BuildContext context) {
    final service = CountryService.instance;
    return ListenableBuilder(
      listenable: service.browsingListenable,
      builder: (context, _) {
        return CountryChip(
          country: service.browsing,
          onTap: () => pickBrowsingCountry(context),
        );
      },
    );
  }
}

/// Opens the country list and browses the chosen country.
Future<void> pickBrowsingCountry(BuildContext context) async {
  final service = CountryService.instance;
  final picked = await showCountryPicker(
    context,
    selected: service.browsing,
    note: HelperAuth().getLogin() ? AppStrings.browseOtherCountryNote : null,
  );
  if (picked != null) await service.browse(picked);
}

/// "أنت تتصفح إعلانات السعودية" with a button back to the user's own
/// country. Shown only while browsing another country.
class BrowsingCountryBanner extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const BrowsingCountryBanner({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final service = CountryService.instance;
    return ListenableBuilder(
      listenable: service.browsingListenable,
      builder: (context, _) {
        if (!service.isBrowsingOtherCountry) return const SizedBox.shrink();
        final browsing = service.browsing;
        return Container(
          margin: margin,
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              CountryFlag(country: browsing, width: 22),
              const SizedBox(width: 8),
              Expanded(
                child: CustomText(
                  text: AppStrings.browsingCountryBanner(browsing.nameAr),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  maxLines: 2,
                ),
              ),
              TextButton(
                onPressed: service.resetBrowsing,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: CustomText(
                  text: AppStrings.backToCountry(service.current.nameAr),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// `≈ 1,830 ر.س` under or beside a KWD price, for users whose country uses
/// another currency. Nothing for Kuwait.
class ApproxPrice extends StatelessWidget {
  final dynamic kwd;
  final double fontSize;

  const ApproxPrice({super.key, required this.kwd, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final text = CountryService.instance.approxPrice(kwd);
    if (text == null) return const SizedBox.shrink();
    return CustomText(
      text: text,
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// In place of a phone number the backend hid (it comes back null):
/// guests are asked to log in, users from another country get the chat.
class HiddenContactNumber extends StatelessWidget {
  /// Opens the chat with the seller (logged-in users only).
  final VoidCallback? onMessage;
  final EdgeInsetsGeometry margin;

  const HiddenContactNumber({
    super.key,
    this.onMessage,
    this.margin = const EdgeInsets.symmetric(vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final guest = !HelperAuth().getLogin();
    final showButton = guest || onMessage != null;
    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            guest ? Icons.lock_outline_rounded : Icons.public_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CustomText(
              text:
                  guest
                      ? AppStrings.loginToSeeContactNumber
                      : AppStrings.contactNumberSameCountryOnly,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
              maxLines: 2,
            ),
          ),
          if (showButton)
            TextButton(
              onPressed: guest ? () => requireLogin(context) : onMessage,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: CustomText(
                text: guest ? AppStrings.login : AppStrings.message,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Kuwait flag drawn in code (no image asset needed). Ratio 1:2.
class KuwaitFlag extends StatelessWidget {
  final double width;
  const KuwaitFlag({super.key, this.width = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: CustomPaint(
          size: Size(width, width / 2),
          painter: _KuwaitFlagPainter(),
        ),
      ),
    );
  }
}

class _KuwaitFlagPainter extends CustomPainter {
  static const _green = Color(0xFF007A3D);
  static const _red = Color(0xFFCE1126);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stripe = h / 3;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, stripe), Paint()..color = _green);
    canvas.drawRect(
      Rect.fromLTWH(0, stripe, w, stripe),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripe * 2, w, stripe),
      Paint()..color = _red,
    );

    // Black trapezoid on the hoist (left) side, always left regardless of RTL.
    final trapezoid =
        Path()
          ..moveTo(0, 0)
          ..lineTo(w / 4, stripe)
          ..lineTo(w / 4, stripe * 2)
          ..lineTo(0, h)
          ..close();
    canvas.drawPath(trapezoid, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
