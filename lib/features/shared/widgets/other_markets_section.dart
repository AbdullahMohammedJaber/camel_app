import 'package:flutter/material.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/markets.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// "Other markets" card in the customer and seller profiles: the two sister
/// markets with their logo, name and link. Tapping one opens its website.
class OtherMarketsSection extends StatelessWidget {
  const OtherMarketsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileMenuGroup(
      title: AppStrings.otherMarketsTitle,
      children: [for (final market in Market.others) _MarketTile(market)],
    );
  }
}

class _MarketTile extends StatelessWidget {
  const _MarketTile(this.market);

  final Market market;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: market.open,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(market.logo, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        text: market.name,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 2),
                      // Mixed Arabic and Latin: keep it left to right.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: CustomText(
                          text: market.link,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
