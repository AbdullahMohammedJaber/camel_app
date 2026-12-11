import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';

/// A category in the picker grid: its icon inside a white circle with a black
/// border, and the name under it. Without an image it shows the name's first
/// letter. The circle is sized from the cell, so it never overflows.
class CategoryCircleTile extends StatelessWidget {
  final String title;
  final String? image;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCircleTile({
    super.key,
    required this.title,
    required this.image,
    required this.onTap,
    this.isSelected = false,
  });

  /// Height kept under the circle for the gap and up to two lines of the name.
  static const double labelHeight = 44;

  /// The grid cell height for a cell [cellWidth] wide.
  static double cellHeight(double cellWidth) =>
      cellWidth * _circleRatio + labelHeight;

  static const double _circleRatio = 0.86;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = (constraints.maxWidth * _circleRatio).clamp(
          0.0,
          (constraints.maxHeight - labelHeight).clamp(0.0, double.infinity),
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            children: [
              _circle(diameter),
              const SizedBox(height: 6),
              SizedBox(
                height: labelHeight - 6,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _circle(double diameter) {
    return SizedBox.square(
      dimension: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: diameter,
            height: diameter,
            padding: EdgeInsets.all(diameter * 0.2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.black,
                width: isSelected ? 2.6 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: _icon(),
          ),
          if (isSelected)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: diameter * 0.26,
                  color: Colors.black,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _icon() {
    final url = AppAssets.parseImageUrl(image ?? '');
    if (url.isEmpty) return _fallback();
    if (url.toLowerCase().split('?').first.endsWith('.svg')) {
      return SvgPicture.network(
        url,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => _fallback(),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (_, __) => _fallback(),
      errorWidget: (_, __, ___) => _fallback(),
    );
  }

  /// The name's first letter, until the category has an image.
  Widget _fallback() {
    final letter = title.trim().isEmpty ? '' : title.trim().characters.first;
    if (letter.isEmpty) {
      return const FittedBox(
        child: Icon(Icons.category_outlined, color: AppColors.black),
      );
    }
    return FittedBox(
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          color: AppColors.black,
        ),
      ),
    );
  }
}
