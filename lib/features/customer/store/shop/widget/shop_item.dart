// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/core/data/response/shop/shop_response.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/customer/store/shop/details_shop.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ShopItem extends StatelessWidget {
  final ShopItemRes shop;
  final double? width;

  const ShopItem({super.key, required this.shop, this.width});

  @override
  Widget build(BuildContext context) {
    final image = shop.image?.toString().trim();
    final fullName = shop.fullName?.trim();
    final title =
        (fullName != null && fullName.isNotEmpty)
            ? fullName
            : shop.storeName?.toString().trim();

    return GestureDetector(
      onTap: () {
        ToWithFade(context, DetailsShopScreen(userId: shop.userId.toString()));
      },
      child: Container(
        width: width ?? wi * 0.55,
        margin: EdgeInsets.only(left: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),

              child:
                  image == null || image.isEmpty
                      ? _ShopLogoFallback()
                      : CachedNetworkImage(
                        imageUrl: AppAssets.parseImageStoreUrl(image),
                        placeholder:
                            (context, url) =>
                                Center(child: CircularProgressIndicator()),
                        errorWidget:
                            (context, url, error) => _ShopLogoFallback(),
                        fit: BoxFit.cover,
                        height: hi * 0.25,
                        width: double.infinity,
                      ),
            ),
            if (title != null && title.isNotEmpty) ...[
              SizedBox(height: hi * 0.01),
              CustomText(
                text: title,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.black,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: hi * 0.01),
            ] else
              SizedBox(height: hi * 0.01),

            Row(
              children: [
                SvgPicture.asset(AppAssets.location),
                SizedBox(width: wi * 0.02),
                Expanded(
                  child: CustomText(
                    text: shop.storeAddress ?? AppStrings.jeddahSaudiArabia,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Color(0xff666666),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            SizedBox(height: hi * 0.015),
            // Row(
            //   children: [
            //     SvgPicture.asset(AppAssets.product),
            //     SizedBox(width: 5),
            //     CustomText(
            //       fontSize: 10,
            //       fontWeight: FontWeight.w400,
            //     ),
            //   ],
            // ),
            // SizedBox(height: hi * 0.01),
            Center(
              child: CustomButton(
                onTap: () {
                  ToWithFade(
                    context,
                    DetailsShopScreen(userId: shop.userId.toString()),
                  );
                },
                title: AppStrings.visitMarket,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopLogoFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: hi * 0.25,
      width: double.infinity,
      color: AppColors.white,
      alignment: Alignment.center,
      child: Image.asset(
        AppAssets.logo,
        fit: BoxFit.contain,
        height: hi * 0.12,
      ),
    );
  }
}
