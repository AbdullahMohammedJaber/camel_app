import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/customer/profile/edit_customer_profile_screen.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// Customer profile header: avatar, name, phone and an explicit edit button.
class SectionImage extends StatelessWidget {
  const SectionImage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerProfileCubit, CustomerProfileState>(
      builder: (context, state) {
        if (state.profileStatus == RequestStatus.loading) {
          return const _HeaderLoading();
        }

        final data = state.profileResponse?.data;
        return _CustomerProfileHeader(
          name: _value(data?.fullName) ?? '',
          phone: _value(data?.phoneNumber),
          imageUrl: _profileImageUrl(data?.profileImage),
          onEdit:
              data == null
                  ? null
                  : () => ToWithFade(
                    context,
                    EditCustomerProfileScreen(data: data),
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

  static String? _profileImageUrl(dynamic value) {
    final image = _value(value);
    if (image == null) return null;
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    return AppAssets.parseImageUrl(image);
  }
}

double _avatarSizeFor(double width) => (width * 0.24).clamp(84.0, 110.0);

class _CustomerProfileHeader extends StatelessWidget {
  final String name;
  final String? phone;
  final String? imageUrl;
  final VoidCallback? onEdit;

  const _CustomerProfileHeader({
    required this.name,
    required this.phone,
    required this.imageUrl,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final avatarSize = _avatarSizeFor(width);
        final compact = width < 360;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, 24, 16, compact ? 16 : 20),
          decoration: profileCardDecoration,
          child: Column(
            children: [
              _Avatar(size: avatarSize, imageUrl: imageUrl, onTap: onEdit),
              const SizedBox(height: 14),
              CustomText(
                text: name.isEmpty ? AppStrings.helloValue('') : name,
                fontSize: compact ? 17 : 19,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (phone != null) ...[
                const SizedBox(height: 4),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: CustomText(
                    text: phone!,
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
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
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
}

class _Avatar extends StatelessWidget {
  final double size;
  final String? imageUrl;
  final VoidCallback? onTap;

  const _Avatar({required this.size, required this.imageUrl, this.onTap});

  @override
  Widget build(BuildContext context) {
    final badgeSize = (size * 0.3).clamp(26.0, 32.0);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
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
                    imageUrl == null
                        ? _ProfilePlaceholder(size: size)
                        : Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => _ProfilePlaceholder(size: size),
                        ),
              ),
            ),
            if (onTap != null)
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: badgeSize * 0.5,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  final double size;

  const _ProfilePlaceholder({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      child: Icon(Icons.person, size: size * 0.58, color: Colors.grey[400]),
    );
  }
}

class _HeaderLoading extends StatelessWidget {
  const _HeaderLoading();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final avatarSize = _avatarSizeFor(constraints.maxWidth);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
          decoration: profileCardDecoration,
          child: Column(
            children: [
              SizedBox(
                width: avatarSize,
                height: avatarSize,
                child: const ClipOval(child: _LoadingBox()),
              ),
              const SizedBox(height: 14),
              const SizedBox(width: 150, height: 18, child: _LoadingBox()),
              const SizedBox(height: 8),
              const SizedBox(width: 100, height: 14, child: _LoadingBox()),
              const SizedBox(height: 16),
              const SizedBox(width: 220, height: 44, child: _LoadingBox()),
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
