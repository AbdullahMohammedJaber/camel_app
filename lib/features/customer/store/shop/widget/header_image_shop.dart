// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class HeaderShopImage extends StatelessWidget {
  final String? coverImage;
  final String? logoImage;
  final String? storeName;

  const HeaderShopImage({
    super.key,
    this.coverImage,
    this.logoImage,
    this.storeName,
  });

  @override
  Widget build(BuildContext context) {
    final coverUrl = _imageUrl(coverImage);
    final logoUrl = _imageUrl(logoImage);

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 160,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                image: DecorationImage(
                  image:
                      coverUrl != null
                          ? NetworkImage(coverUrl)
                          : const AssetImage(AppAssets.logo) as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Positioned(
              right: 24,
              top: 10,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          AppAssets.arrowLeft,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    AppStrings.profileSeller,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              bottom: -50,
              right: 24,
              left: 24,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 38,
                      backgroundImage:
                          logoUrl != null
                              ? NetworkImage(logoUrl)
                              : const AssetImage(AppAssets.logoCircle)
                                  as ImageProvider,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 50,
                      color: Colors.transparent,
                      alignment: Alignment.bottomRight,
                      child: CustomText(
                        text: storeName ?? AppStrings.mtjr,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 50),
      ],
    );
  }

  static String? _imageUrl(String? value) {
    final image = value?.trim();
    if (image == null || image.isEmpty) return null;
    return AppAssets.parseImageUrl(image);
  }
}
