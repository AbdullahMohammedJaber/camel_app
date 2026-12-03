// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class VOtpScreen extends StatefulWidget {
  final String phone;

  const VOtpScreen({super.key, required this.phone});

  @override
  State<VOtpScreen> createState() => _VOtpScreenState();
}

class _VOtpScreenState extends State<VOtpScreen> {
  final focusNode = FocusNode();
  final pinInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().startOtpTimer();
  }

  @override
  void dispose() {
    focusNode.dispose();
    pinInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 45,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w500,
        color: AppColors.black,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
      ),
    );

    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen:
          (previous, current) =>
              previous.verifyCodeStatus != current.verifyCodeStatus,
      listener: (context, state) {
        if (state.verifyCodeStatus == AuthStatus.success) {
          toRemoveAll(LoginScreen());
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              toRemoveAll(LoginScreen());
            }
          },
          child: Scaffold(
            appBar: AppBar(toolbarHeight: 0),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(
                    context,
                    AppStrings.rmzAlthqqOTP,
                    onBack: () => toRemoveAll(LoginScreen()),
                  ),
                  SizedBox(height: hi * 0.01),
                  const Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.045),
                  const Center(
                    child: CustomText(
                      text: AppStrings.enterKwdAlthqq,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: CustomText(
                      text: AppStrings.otpSentToWhatsapp(
                        _displayPhone(widget.phone),
                      ),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textPrimary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 34),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Pinput(
                      length: 6,
                      controller: pinInputController,
                      focusNode: focusNode,
                      defaultPinTheme: defaultPinTheme,
                      keyboardType: TextInputType.number,
                      separatorBuilder: (index) => const SizedBox(width: 10),
                      validator: (value) {
                        return value == null || value.length < 6
                            ? AppStrings.rmzAlthqqNotValid
                            : null;
                      },
                      hapticFeedbackType: HapticFeedbackType.vibrate,
                      onChanged: (pin) {
                        setState(() {});
                      },
                      onCompleted: (pin) {
                        pinInputController.text = pin;
                        setState(() {});
                      },
                      cursor: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 15,
                            height: 1,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                      focusedPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          borderRadius: BorderRadius.circular(7),
                          color: AppColors.white,
                          border: Border.all(color: AppColors.primary),
                        ),
                      ),
                      submittedPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          borderRadius: BorderRadius.circular(7),
                          color: AppColors.white,
                          border: Border.all(color: AppColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  CustomText(
                    text:
                        '00:${state.otpRemainingSeconds < 10 ? '0${state.otpRemainingSeconds}' : state.otpRemainingSeconds}',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(height: 10),
                  if (state.canResendOtp)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CustomText(
                          text: AppStrings.lmYslkAlkwd,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () async {
                            pinInputController.clear();
                            context.read<AuthCubit>().resendCodeOtp(
                              phone: widget.phone,
                              goLogin: false,
                            );
                          },
                          child: const CustomText(
                            text: AppStrings.retryAlirsal,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 33),
                    child: CustomButton(
                      title:
                          state.verifyCodeStatus == AuthStatus.loading
                              ? true
                              : AppStrings.send,
                      sizeTitle: 16,
                      radius: 8,
                      colorButton: AppColors.primary,
                      onTap: () {
                        context.read<AuthCubit>().vOtp(
                          phone: widget.phone,
                          code: pinInputController.text,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _displayPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('965') && digits.length == 11) {
      return '+965 ${digits.substring(3)}';
    }
    return phone;
  }
}
