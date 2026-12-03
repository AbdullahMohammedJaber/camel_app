import 'package:flutter/material.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class AccountRejectedScreen extends StatelessWidget {
  final String? reason;

  const AccountRejectedScreen({super.key, this.reason});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: hi * 0.02),
            arrowLift(context, 'توثيق الحساب'),
            SizedBox(height: hi * 0.01),
            const Divider(color: AppColors.border, thickness: 1),
            const SizedBox(height: 34),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                height: 113,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE0DD),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF8C9C4)),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cancel_outlined,
                      color: AppColors.error,
                      size: 25,
                    ),
                    SizedBox(height: 12),
                    CustomText(
                      text: 'تم رفض الملفات من قبل المدير',
                      color: AppColors.error,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: AccountRejectionReasonText(reason: reason),
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: CustomButton(
                title: 'عودة',
                radius: 8,
                heightButton: 42,
                colorButton: AppColors.primary,
                onTap: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountRejectionReasonText extends StatelessWidget {
  final String? reason;
  static const String _defaultRejectionReason =
      'تم رفض توثيق الحساب من قبل المدير';

  const AccountRejectionReasonText({super.key, this.reason});

  @override
  Widget build(BuildContext context) {
    final rejectionReason = reason?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: 'سبب الرفض :',
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        const SizedBox(height: 8),
        CustomText(
          text:
              rejectionReason?.isNotEmpty == true
                  ? rejectionReason!
                  : _defaultRejectionReason,
          color: AppColors.black,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          overflow: TextOverflow.visible,
        ),
      ],
    );
  }
}
