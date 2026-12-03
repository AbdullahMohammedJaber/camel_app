import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:camel_market/util/theme/font_manager.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class TermsAndPrivacyText extends StatelessWidget {
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;
  final Color? normalTextColor;
  final Color? linkColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;

  const TermsAndPrivacyText({
    super.key,
    this.onTermsTap,
    this.onPrivacyTap,
    this.normalTextColor,
    this.linkColor,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: textAlign ?? TextAlign.start,
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize ?? 13,
          fontWeight: fontWeight ?? FontWeight.w400,

          color: normalTextColor ?? const Color(0xFF6B7280),
          fontFamily: FontConstants.fontFamily,
          height: 1.6,
        ),
        children: [
          const TextSpan(text: AppStrings.byContinuingYouAgreeOn),
          TextSpan(
            text: AppStrings.termsService,
            style: TextStyle(
              color: linkColor ?? const Color(0xFFF59E0B),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: linkColor ?? const Color(0xFFF59E0B),
            ),
            recognizer:
                TapGestureRecognizer()
                  ..onTap = () {
                    if (onTermsTap != null) {
                      onTermsTap!();
                    }
                  },
          ),
          const TextSpan(text: AppStrings.w),
          TextSpan(
            text: AppStrings.policyPrivacy,
            style: TextStyle(
              color: linkColor ?? const Color(0xFFF59E0B),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: linkColor ?? const Color(0xFFF59E0B),
            ),
            recognizer:
                TapGestureRecognizer()
                  ..onTap = () {
                    if (onPrivacyTap != null) {
                      onPrivacyTap!();
                    }
                  },
          ),
        ],
      ),
    );
  }
}
