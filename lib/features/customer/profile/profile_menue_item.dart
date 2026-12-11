import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// A single tappable row in the profile menus.
///
/// Full-width tap target (min 56px), icon tile, title that never overflows,
/// and a direction-aware chevron so the row reads clearly as "opens something".
class ProfileMenuItem extends StatelessWidget {
  final String icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;
  final bool isTablet;
  final Color colotTitle;
  final bool showChevron;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    this.iconColor = AppColors.primary,
    required this.title,
    required this.onTap,
    this.isTablet = false,
    this.colotTitle = AppColors.black,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: SvgPicture.asset(icon, width: 20, height: 20),
                  ),
                ),
                SizedBox(width: isTablet ? 16 : 12),
                Expanded(
                  child: CustomText(
                    text: title,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colotTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showChevron)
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

/// A titled card that groups related [ProfileMenuItem]s.
class ProfileMenuGroup extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const ProfileMenuGroup({super.key, this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: CustomText(
              text: title!,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        DecoratedBox(
          decoration: profileCardDecoration,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}

/// Shared card look for every block on the profile pages.
final BoxDecoration profileCardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(18),
  border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ],
);
