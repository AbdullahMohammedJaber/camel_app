import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
import 'package:camel_market/features/auth/privacy_policy_screen.dart';
import 'package:camel_market/features/auth/v_otp.dart';
import 'package:camel_market/features/auth/widget/country_phone.dart';
import 'package:camel_market/features/auth/widget/terms_privacy.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/custom_validation.dart';
import 'package:camel_market/util/phone_input_formatter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  /// Chosen at signup and fixed afterwards (the backend never changes it).
  Country _country = CountryService.instance.current;

  final TextEditingController countryController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();

  final _key = GlobalKey<FormState>();

  @override
  void initState() {
    context.read<AuthCubit>().resetAll();
    super.initState();
    countryController.text = _countryLabel(_country);
    CountryService.instance.load().then((_) {
      if (!mounted) return;
      // Same id, fresh phone rules / name from the server.
      _setCountry(CountryService.instance.byId(_country.id));
    });
  }

  String _countryLabel(Country country) =>
      '${country.flag}  ${country.nameAr}'.trim();

  void _setCountry(Country country) {
    setState(() {
      _country = country;
      countryController.text = _countryLabel(country);
      phoneController.text = CountryPhoneInputFormatter.normalize(
        phoneController.text,
        country,
      );
    });
  }

  Future<void> _pickCountry() async {
    FocusScope.of(context).unfocus();
    final picked = await showCountryPicker(
      context,
      selected: _country,
      note: AppStrings.countryFixedAfterSignup,
    );
    if (picked != null && mounted) _setCountry(picked);
  }

  @override
  void dispose() {
    countryController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  String get _normalizedPhone => _country.fullPhone(phoneController.text);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen:
          (previous, current) =>
              previous.registerStatus != current.registerStatus,
      listener: (context, state) {
        if (state.registerStatus == AuthStatus.success &&
            state.registeredPhone != null) {
          ToRemove(context, VOtpScreen(phone: state.registeredPhone!));
        }
      },
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();

        return Scaffold(
          appBar: AppBar(toolbarHeight: 0),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Form(
              key: _key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(context, AppStrings.signup),
                  SizedBox(height: hi * 0.01),
                  const Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.02),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 33),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ..._buildInfoStep(state, cubit),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomText(
                              text: AppStrings.have_account,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.black,
                            ),
                            const SizedBox(width: 5),
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: 44,
                                color: Colors.transparent,
                                child: Center(
                                  child: CustomText(
                                    text: AppStrings.login,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: hi * 0.06),
                      ],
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

  List<Widget> _buildInfoStep(AuthState state, AuthCubit cubit) {
    return [
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: CustomText(
          text: AppStrings.registrationAs,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 15),
      _AccountTypeSelector(
        selectedType: state.selectedSignupAccountType,
        onChanged: cubit.selectSignupAccountType,
      ),

      ValidateWidget(
        validator: (value) {
          if (nameController.text.trim().isEmpty) {
            return AppStrings.requiredInput;
          }
          return null;
        },
        child: CustomTextFormField(
          label: AppStrings.name,
          hint: AppStrings.enter_name,
          keyboardType: TextInputType.name,
          controller: nameController,
          borderRadius: 8,
        ),
      ),
      const SizedBox(height: 15),
      CustomTextFormField(
        label: AppStrings.country,
        controller: countryController,
        readOnly: true,
        onTap: _pickCountry,
        borderRadius: 8,
        suffixIcon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Colors.grey.shade700,
        ),
      ),
      const SizedBox(height: 6),
      const CustomText(
        text: AppStrings.countryFixedAfterSignup,
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      const SizedBox(height: 15),
      ValidateWidget(
        validator:
            (_) => validateLocalPhone(
              phoneController.text,
              _country,
              strict: true,
            ),
        child: CustomTextFormField(
          label: AppStrings.phone,
          hint: _country.isKuwait ? '5XXXXXXX' : 'X' * _country.phoneLength,
          keyboardType: TextInputType.phone,
          controller: phoneController,
          borderRadius: 8,
          maxLength: _country.phoneLength,
          textAlign: TextAlign.left,
          inputFormatters: [CountryPhoneInputFormatter(_country)],
          suffixIcon: CountryPhonePrefix(
            country: _country,
            onTap: _pickCountry,
          ),
        ),
      ),
      const SizedBox(height: 15),
      ValidateWidget(
        validator: (value) {
          if (passwordController.text.isEmpty) {
            return AppStrings.requiredInput;
          }
          if (passwordController.text.length < 6) {
            return AppStrings.passwordPasswordMustAnTkwnNumberKhanatOnLeast;
          }
          return null;
        },
        child: CustomTextFormField(
          label: AppStrings.password,
          hint: AppStrings.enter_password,
          isPassword: true,
          controller: passwordController,
          keyboardType: TextInputType.visiblePassword,
          borderRadius: 8,
        ),
      ),
      const SizedBox(height: 15),
      ValidateWidget(
        validator: (value) {
          if (confirmPasswordController.text.isEmpty) {
            return AppStrings.requiredInput;
          } else if (confirmPasswordController.text !=
              passwordController.text) {
            return AppStrings.confirmPasswordNotEqual;
          }
          return null;
        },
        child: CustomTextFormField(
          label: AppStrings.confirm_password,
          hint: AppStrings.enter_confirm_password,
          isPassword: true,
          controller: confirmPasswordController,
          keyboardType: TextInputType.visiblePassword,
          borderRadius: 8,
        ),
      ),
      const SizedBox(height: 18),
      _termsText(),
      const SizedBox(height: 20),
      _signupButton(state, cubit),
    ];
  }

  Widget _termsText() {
    return TermsAndPrivacyText(
      onPrivacyTap: () => ToWithFade(context, const PrivacyPolicyScreen()),
      onTermsTap: () => ToWithFade(context, const TermsOfServiceScreen()),
    );
  }

  Widget _signupButton(AuthState state, AuthCubit cubit) {
    return CustomButton(
      title:
          state.registerStatus == AuthStatus.loading ? true : AppStrings.signup,
      radius: 8,
      onTap: () {
        if (state.registerStatus == AuthStatus.loading) return;
        if (!_key.currentState!.validate()) return;
        FocusScope.of(context).unfocus();
        cubit.signupFunction(
          phone: _normalizedPhone,
          password: passwordController.text,
          name: nameController.text.trim(),
          countryId: _country.id,
        );
      },
    );
  }
}

class _AccountTypeSelector extends StatelessWidget {
  final SignupAccountType selectedType;
  final ValueChanged<SignupAccountType> onChanged;

  const _AccountTypeSelector({
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = SignupAccountType.values.length;
        const itemHeight = 84.0;
        const spacing = 10.0;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: SignupAccountType.values.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: itemHeight,
          ),
          itemBuilder: (context, index) {
            final type = SignupAccountType.values[index];
            final selected = selectedType == type;

            return _AccountTypeOption(
              type: type,
              selected: selected,
              onTap: () => onChanged(type),
            );
          },
        );
      },
    );
  }
}

class _AccountTypeOption extends StatelessWidget {
  final SignupAccountType type;
  final bool selected;
  final VoidCallback onTap;

  const _AccountTypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color:
                selected
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: selected ? 1.4 : 1,
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  _iconForType(type),
                  size: 19,
                  color: selected ? AppColors.white : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              CustomText(
                text: type.title,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textPrimary,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForType(SignupAccountType type) {
    switch (type) {
      case SignupAccountType.customer:
        return Icons.person_outline_rounded;
      case SignupAccountType.storeOwner:
        return Icons.storefront_outlined;
      case SignupAccountType.stableOwner:
        return Icons.home_work_outlined;
    }
  }
}
