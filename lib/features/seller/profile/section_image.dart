import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/features/seller/profile/edit_store_owner_profile_screen.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// Store / stable owner header: cover image, logo, name, points and an
/// explicit edit button. Height follows its content (no fixed math).
class SectionImageSeller extends StatelessWidget {
  const SectionImageSeller({super.key});

  @override
  Widget build(BuildContext context) {
    final role = HelperAuth().getUser()?.data?.role;
    final canShowImageSection = role.isStoreOwnerRole || role.isStableOwnerRole;
    if (!canShowImageSection) return const SizedBox.shrink();

    final sellerState = context.watch<HomeSellerCubit>().state;
    if (sellerState.dataSellerRequestStatus == RequestStatus.loading) {
      return const _HeaderLayout(loading: true);
    }

    final profileData = sellerState.dataSellerResponse?.data;
    if (profileData == null) return const SizedBox.shrink();

    final name =
        _value(profileData.fullName) ??
        _value(profileData.storeName) ??
        _value(HelperAuth().getUser()?.data?.fullname) ??
        '';

    return _HeaderLayout(
      name: name,
      points: _formatNumber(profileData.points ?? 0),
      logoUrl: _storeImageUrl(profileData.logo),
      coverUrl: _storeImageUrl(profileData.coverImage),
      onEdit:
          () => ToWithFade(
            context,
            EditStoreOwnerProfileScreen(data: profileData),
          ),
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

class _HeaderLayout extends StatelessWidget {
  final bool loading;
  final String name;
  final String points;
  final String? logoUrl;
  final String? coverUrl;
  final VoidCallback? onEdit;

  const _HeaderLayout({
    this.loading = false,
    this.name = '',
    this.points = '0',
    this.logoUrl,
    this.coverUrl,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < 360;
        final avatarSize = (width * 0.22).clamp(80.0, 100.0);
        final coverHeight = (width * 0.32).clamp(110.0, 160.0);

        return Container(
          decoration: profileCardDecoration,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Cover with the logo overlapping its bottom edge.
              SizedBox(
                height: coverHeight + avatarSize / 2,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    SizedBox(
                      height: coverHeight,
                      width: double.infinity,
                      child:
                          loading
                              ? const _LoadingBox(radius: 0)
                              : _CoverImage(url: coverUrl),
                    ),
                    Positioned(
                      bottom: 0,
                      child: _Logo(
                        size: avatarSize,
                        url: logoUrl,
                        loading: loading,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, compact ? 16 : 20),
                child:
                    loading
                        ? const Column(
                          children: [
                            SizedBox(
                              width: 150,
                              height: 18,
                              child: _LoadingBox(),
                            ),
                            SizedBox(height: 10),
                            SizedBox(width: 90, height: 24, child: _LoadingBox()),
                            SizedBox(height: 16),
                            SizedBox(
                              width: 220,
                              height: 44,
                              child: _LoadingBox(),
                            ),
                          ],
                        )
                        : Column(
                          children: [
                            CustomText(
                              text: name,
                              fontSize: compact ? 17 : 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.black,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            _PointsChip(points: points),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: compact ? double.infinity : 220,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: onEdit,
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const CustomText(
                                  text: AppStrings.editProfile,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PointsChip extends StatelessWidget {
  final String points;

  const _PointsChip({required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF3DC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFD8AD27), size: 18),
          const SizedBox(width: 4),
          Flexible(
            child: CustomText(
              text: AppStrings.valueNqth(points),
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8A6A12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final double size;
  final String? url;
  final bool loading;

  const _Logo({required this.size, required this.url, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.ivory,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child:
            loading
                ? const _LoadingBox(radius: 0)
                : url == null
                ? _LogoPlaceholder(size: size)
                : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _LogoPlaceholder(size: size),
                ),
      ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  final String? url;

  const _CoverImage({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url == null) return const _CoverPlaceholder();
    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const _CoverPlaceholder(),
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
    // Fills the whole circle; ivory is the logo's own background.
    return Container(
      width: size,
      height: size,
      color: AppColors.ivory,
      child: Image.asset(AppAssets.logoCircle, fit: BoxFit.cover),
    );
  }
}

class _LoadingBox extends StatelessWidget {
  final double radius;

  const _LoadingBox({this.radius = 10});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
