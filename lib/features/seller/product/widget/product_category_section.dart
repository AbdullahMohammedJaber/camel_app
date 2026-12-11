import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/seller/product/widget/section_title.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ProductCategorySection extends StatelessWidget {
  final String selectedCategory;
  final VoidCallback onTap;
  final bool readOnly;

  const ProductCategorySection({
    super.key,
    required this.selectedCategory,
    required this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    const border = Color(0xFFE7E7E7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(AppStrings.category),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: readOnly ? null : onTap,
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: readOnly ? const Color(0xFFF5F5F5) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Expanded(
                  child:
                      selectedCategory.trim().isEmpty
                          ? CustomText(
                            text: AppStrings.selectCategoryHint,
                            fontSize: 14,
                            color: Colors.grey.shade400,
                          )
                          : CustomText(
                            text: selectedCategory,
                            color:
                                readOnly
                                    ? const Color(0xFF7F7F7F)
                                    : AppColors.black,
                          ),
                ),
                if (!readOnly) SvgPicture.asset(AppAssets.dropDown),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
