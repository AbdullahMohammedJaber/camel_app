// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/custom_validation.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const String _kuwaitPrefix = '965';

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  String get _normalizedPhone =>
      '+$_kuwaitPrefix${_phoneController.text.trim()}';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen:
          (previous, current) =>
              previous.forgotPasswordStatus != current.forgotPasswordStatus,
      listener: (context, state) {
        if (state.forgotPasswordStatus == AuthStatus.success &&
            state.registeredPhone != null) {
          ToWithFade(
            context,
            ResetPasswordScreen(phone: state.registeredPhone!),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(toolbarHeight: 0),
          body: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(context, AppStrings.forgetPassword),
                  SizedBox(height: hi * 0.01),
                  const Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.05),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: CustomText(
                      text: 'أدخل رقم الهاتف لإرسال رمز التحقق',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: hi * 0.035),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ValidateWidget(
                      validator: (_) => _validateKuwaitPhone(),
                      child: CustomTextFormField(
                        label: AppStrings.phone,
                        hint: '0',
                        keyboardType: TextInputType.phone,
                        controller: _phoneController,
                        maxLength: 8,
                        textAlign: TextAlign.left,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8),
                        ],
                        suffixIcon: const _KuwaitPhonePrefix(),
                      ),
                    ),
                  ),
                  SizedBox(height: hi * 0.035),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: CustomButton(
                      title:
                          state.forgotPasswordStatus == AuthStatus.loading
                              ? true
                              : AppStrings.send,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().forgetPassword(
                            phone: _normalizedPhone,
                          );
                        }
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

  String? _validateKuwaitPhone() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      return AppStrings.requiredInput;
    }
    if (phone.startsWith('0') || phone.startsWith('+')) {
      return AppStrings.aktbAlrqmWithoutZeroWbdwn;
    }
    if (!RegExp(r'^[569]\d{7}$').hasMatch(phone)) {
      return AppStrings.kuwaitiPhoneMustBe8DigitsAndStartWith569;
    }
    return null;
  }
}

class ResetPasswordScreen extends StatefulWidget {
  final String phone;

  const ResetPasswordScreen({super.key, required this.phone});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();
  final _pinInputController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _focusNode.dispose();
    _pinInputController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(toolbarHeight: 0),
          body: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(context, 'إعادة تعيين كلمة المرور'),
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
                  const SizedBox(height: 22),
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
                  const SizedBox(height: 30),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Pinput(
                      length: 6,
                      controller: _pinInputController,
                      focusNode: _focusNode,
                      defaultPinTheme: defaultPinTheme,
                      keyboardType: TextInputType.number,
                      separatorBuilder: (index) => const SizedBox(width: 10),
                      hapticFeedbackType: HapticFeedbackType.vibrate,
                      onChanged: (_) => setState(() {}),
                      onCompleted: (pin) {
                        _pinInputController.text = pin;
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
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ValidateWidget(
                      validator: (_) {
                        if (_passwordController.text.isEmpty) {
                          return AppStrings.requiredInput;
                        }
                        if (_passwordController.text.length < 6) {
                          return AppStrings
                              .passwordPasswordMustAnTkwnNumberKhanatOnLeast;
                        }
                        return null;
                      },
                      child: CustomTextFormField(
                        label: 'كلمة المرور الجديدة',
                        hint: AppStrings.enter_password,
                        isPassword: true,
                        keyboardType: TextInputType.visiblePassword,
                        controller: _passwordController,
                      ),
                    ),
                  ),
                  SizedBox(height: hi * 0.02),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ValidateWidget(
                      validator: (_) {
                        if (_confirmPasswordController.text.isEmpty) {
                          return AppStrings.requiredInput;
                        }
                        if (_confirmPasswordController.text !=
                            _passwordController.text) {
                          return AppStrings.confirmPasswordNotEqual;
                        }
                        return null;
                      },
                      child: CustomTextFormField(
                        label: 'تأكيد كلمة المرور الجديدة',
                        hint: AppStrings.enter_confirm_password,
                        isPassword: true,
                        keyboardType: TextInputType.visiblePassword,
                        controller: _confirmPasswordController,
                      ),
                    ),
                  ),
                  SizedBox(height: hi * 0.035),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: CustomButton(
                      title:
                          state.resetPasswordStatus == AuthStatus.loading
                              ? true
                              : AppStrings.send,
                      onTap: () {
                        if (_pinInputController.text.length < 6) {
                          showMessage(
                            AppStrings.rmzAlthqqNotValid,
                            value: false,
                          );
                          return;
                        }
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().resetPassword(
                            phone: widget.phone,
                            otpCode: _pinInputController.text,
                            newPassword: _passwordController.text,
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(height: hi * 0.04),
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

class _KuwaitPhonePrefix extends StatelessWidget {
  const _KuwaitPhonePrefix();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 78,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CustomText(
              text: '+965',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.black,
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Colors.grey.shade700,
            ),
            const SizedBox(width: 8),
            Container(width: 1, height: 24, color: AppColors.border),
          ],
        ),
      ),
    );
  }
}
