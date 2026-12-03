import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/features/seller/profile/edit_store_owner_profile_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SectionImageSeller extends StatelessWidget {
  const SectionImageSeller({super.key});

  @override
  Widget build(BuildContext context) {
    final role = HelperAuth().getUser()?.data?.role;
    final canShowImageSection = role.isStoreOwnerRole || role.isStableOwnerRole;
    if (!canShowImageSection) return const SizedBox.shrink();

    final sellerState = context.watch<HomeSellerCubit>().state;
    if (sellerState.dataSellerRequestStatus == RequestStatus.loading) {
      return const _SectionImageLoading();
    }

    final profileData = sellerState.dataSellerResponse?.data;
    if (profileData == null) return const SizedBox.shrink();

    final name =
        _value(profileData.fullName) ??
        _value(profileData.storeName) ??
        _value(HelperAuth().getUser()?.data?.fullname) ??
        '';
    final logoUrl = _storeImageUrl(profileData.logo);
    final coverUrl = _storeImageUrl(profileData.coverImage);
    final points = _formatNumber(profileData.points ?? 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final availableWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : screenWidth;
        final horizontalMargin = availableWidth < 360 ? 12.0 : 16.0;
        final avatarSize = (availableWidth * 0.24).clamp(82.0, 104.0);
        final coverHeight = (availableWidth * 0.35).clamp(118.0, 152.0);
        final cardTopOverlap = (avatarSize * 0.34).clamp(28.0, 36.0);
        final avatarOverlapInCard = cardTopOverlap + avatarSize / 2;
        final cardHeight = (avatarOverlapInCard + 86).clamp(150.0, 166.0);
        final sectionHeight = coverHeight - cardTopOverlap + cardHeight;
        final contentTopPadding = avatarOverlapInCard + 14;

        return SizedBox(
          height: sectionHeight,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: coverHeight,
                child: _CoverImage(url: coverUrl),
              ),
              PositionedDirectional(
                start: horizontalMargin,
                end: horizontalMargin,
                top: coverHeight - cardTopOverlap,
                child: Container(
                  height: cardHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.white,
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 18,
                      end: 18,
                      top: contentTopPadding,
                      bottom: 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: CustomText(
                                text: AppStrings.helloValue2(name),
                                fontSize: availableWidth < 360 ? 15 : 18,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                ToWithFade(
                                  context,
                                  EditStoreOwnerProfileScreen(
                                    data: profileData,
                                  ),
                                );
                              },
                              child: SizedBox(
                                height: 32,
                                width: 32,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFF7F1DE),
                                    border: Border.all(
                                      color: const Color(0xFFEADCA9),
                                    ),
                                  ),
                                  child: SvgPicture.asset(
                                    AppAssets.edit,
                                    fit: BoxFit.scaleDown,
                                    width: 17,
                                    height: 17,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFD8AD27),
                              size: 25,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: CustomText(
                                text: AppStrings.valueNqth(points),
                                fontSize: availableWidth < 360 ? 15 : 17,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: coverHeight - avatarSize / 2,
                child: Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(color: AppColors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child:
                        logoUrl == null
                            ? _LogoPlaceholder(size: avatarSize)
                            : Image.network(
                              logoUrl,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                                      _LogoPlaceholder(size: avatarSize),
                            ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  static String? _storeImageUrl(dynamic value) {
    final image = _value(value);
    if (image == null) return null;
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    return AppAssets.parseImageStoreUrl(image);
  }

  static String _formatNumber(num value) {
    if (value % 1 == 0) return value.toInt().toString();
    return value.toString();
  }
}

class _CoverImage extends StatelessWidget {
  final String? url;

  const _CoverImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child:
          url == null
              ? const _CoverPlaceholder()
              : Image.network(
                url!,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => const _CoverPlaceholder(),
              ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE9EFEA),
      child: Center(
        child: Image.asset(AppAssets.logo, width: 96, fit: BoxFit.contain),
      ),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  final double size;

  const _LogoPlaceholder({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.all(size * 0.18),
      child: Image.asset(AppAssets.logo, fit: BoxFit.contain),
    );
  }
}

class _SectionImageLoading extends StatelessWidget {
  const _SectionImageLoading();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final availableWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : screenWidth;
        final horizontalMargin = availableWidth < 360 ? 12.0 : 16.0;
        final avatarSize = (availableWidth * 0.24).clamp(82.0, 104.0);
        final coverHeight = (availableWidth * 0.35).clamp(118.0, 152.0);
        final cardTopOverlap = (avatarSize * 0.34).clamp(28.0, 36.0);
        final avatarOverlapInCard = cardTopOverlap + avatarSize / 2;
        final cardHeight = (avatarOverlapInCard + 86).clamp(150.0, 166.0);
        final sectionHeight = coverHeight - cardTopOverlap + cardHeight;
        final contentTopPadding = avatarOverlapInCard + 14;

        return SizedBox(
          height: sectionHeight,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: coverHeight,
                child: const ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                  child: _LoadingBox(),
                ),
              ),
              PositionedDirectional(
                start: horizontalMargin,
                end: horizontalMargin,
                top: coverHeight - cardTopOverlap,
                child: Container(
                  height: cardHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.white,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 18,
                      end: 18,
                      top: contentTopPadding,
                      bottom: 18,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: const [
                        SizedBox(width: 150, height: 18, child: _LoadingBox()),
                        SizedBox(height: 10),
                        SizedBox(width: 92, height: 18, child: _LoadingBox()),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: coverHeight - avatarSize / 2,
                child: Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(color: AppColors.white, width: 3),
                  ),
                  child: const ClipOval(child: _LoadingBox()),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
