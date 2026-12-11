import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/auth/forgot_password.dart';
import 'package:camel_market/features/customer/root/root_customer_screen.dart';
import 'package:camel_market/features/auth/signup.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/widgets/custom_validation.dart';
import 'package:camel_market/util/kuwait_phone_input_formatter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _kuwaitPrefix = '965';

  @override
  void initState() {
    context.read<AuthCubit>().resetAll();
    super.initState();
  }

  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final _key = GlobalKey<FormState>();
  String get _normalizedPhone => _kuwaitPrefix + phoneController.text.trim();

  @override
  void dispose() {
    super.dispose();
    phoneController.dispose();
    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(toolbarHeight: 0),
          body: SingleChildScrollView(
            child: Form(
              key: _key,
              child: Column(
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(context, AppStrings.login, canBack: false),
                  SizedBox(height: hi * 0.01),
                  Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.05),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ValidateWidget(
                      validator: (value) {
                        final phone = phoneController.text.trim();
                        if (phone.isEmpty) {
                          return AppStrings.requiredInput;
                        }
                        if (phone.startsWith('0') || phone.startsWith('+')) {
                          return AppStrings.aktbAlrqmWithoutZeroWbdwn;
                        }
                        if (!RegExp(r'^[569]\d{7}$').hasMatch(phone)) {
                          return AppStrings
                              .kuwaitiPhoneMustBe8DigitsAndStartWith569;
                        }
                        return null;
                      },
                      child: CustomTextFormField(
                        label: AppStrings.phone,
                        hint: '5XXXXXXX',
                        keyboardType: TextInputType.phone,
                        controller: phoneController,
                        maxLength: 8,
                        textAlign: TextAlign.left,
                        inputFormatters: [KuwaitPhoneInputFormatter()],
                        suffixIcon: const _KuwaitPhonePrefix(),
                      ),
                    ),
                  ),
                  SizedBox(height: hi * 0.02),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ValidateWidget(
                      validator: (value) {
                        if (passwordController.text.isEmpty) {
                          return AppStrings.requiredInput;
                        }
                        return null;
                      },
                      child: CustomTextFormField(
                        label: AppStrings.password,
                        hint: AppStrings.enter_password,
                        isPassword: true,
                        keyboardType: TextInputType.visiblePassword,
                        controller: passwordController,
                      ),
                    ),
                  ),
                  SizedBox(height: hi * 0.02),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            ToWithFade(context, const ForgotPasswordScreen());
                          },
                          child: Container(
                            height: 50,
                            color: Colors.transparent,
                            child: Center(
                              child: CustomText(
                                text: AppStrings.forgetPassword,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: hi * 0.02),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: CustomButton(
                      title:
                          state.loginStatus == AuthStatus.loading
                              ? true
                              : AppStrings.login,
                      onTap: () {
                        if (_key.currentState!.validate()) {
                          context.read<AuthCubit>().loginFunction(
                            phone: "+$_normalizedPhone",
                            password: passwordController.text,
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(height: hi * 0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        text: AppStrings.dont_have_account,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.black,
                      ),
                      SizedBox(width: 5),

                      GestureDetector(
                        onTap: () {
                          ToWithFade(context, SignupScreen());
                        },
                        child: Container(
                          height: 50,
                          color: Colors.transparent,
                          child: Center(
                            child: CustomText(
                              text: AppStrings.signup,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: hi * 0.01),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Divider(color: AppColors.border, thickness: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: CustomText(
                            text: AppStrings.or,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Expanded(
                          child: Divider(color: AppColors.border, thickness: 1),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: hi * 0.02),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: _GuestButton(),
                  ),
                  SizedBox(height: hi * 0.02),

                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 12),
                  //   child: Row(
                  //     children: [
                  //       Expanded(
                  //         child: Divider(color: AppColors.border, thickness: 1),
                  //       ),
                  //       Padding(
                  //         padding: const EdgeInsets.symmetric(horizontal: 15),
                  //         child: CustomText(
                  //           text: AppStrings.or,
                  //           fontSize: 12,
                  //           fontWeight: FontWeight.w400,
                  //           color: AppColors.black,
                  //         ),
                  //       ),
                  //       Expanded(
                  //         child: Divider(color: AppColors.border, thickness: 1),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // SizedBox(height: hi * 0.01),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: [
                  //     GestureDetector(
                  //       onTap: () {},
                  //       child: Container(
                  //         height: 50,
                  //         width: wi * 0.9,
                  //         decoration: BoxDecoration(
                  //           color: AppColors.white,
                  //           borderRadius: BorderRadius.circular(10),
                  //           border: Border.all(
                  //             color: AppColors.border,
                  //             width: 1,
                  //           ),
                  //         ),
                  //         child: Row(
                  //           mainAxisAlignment: MainAxisAlignment.center,
                  //           children: [
                  //             CustomText(text: AppStrings.signin_google),
                  //             SizedBox(width: 10),
                  //             SvgPicture.asset(
                  //               AppAssets.google,
                  //               height: 24,
                  //               width: 24,
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  SizedBox(height: hi * 0.1),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GuestButton extends StatelessWidget {
  const _GuestButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => toRemoveAll(const RootCustomerScreen()),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 22,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              CustomText(
                text: AppStrings.browseAsGuest,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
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
