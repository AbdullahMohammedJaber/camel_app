import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/privacy_policy_screen.dart';
import 'package:camel_market/features/auth/v_otp.dart';
import 'package:camel_market/features/auth/widget/terms_privacy.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/custom_validation.dart';
import 'package:camel_market/util/kuwait_phone_input_formatter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const String _kuwaitPrefix = '965';

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();

  final _key = GlobalKey<FormState>();
  int _currentStep = 0;

  @override
  void initState() {
    context.read<AuthCubit>().resetAll();
    super.initState();
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  String get _normalizedPhone => _kuwaitPrefix + phoneController.text.trim();

  void _goToIdentityStep() {
    FocusScope.of(context).unfocus();
    if (_key.currentState!.validate()) {
      setState(() => _currentStep = 1);
    }
  }

  void _goToDataStep() {
    setState(() => _currentStep = 0);
  }

  Future<void> _showImageSourceDialog(
    BuildContext context,
    SignupIdentityImageType type,
  ) async {
    final cubit = context.read<AuthCubit>();

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return BlocProvider.value(
          value: cubit,
          child: SelectionBottomSheet(
            title: AppStrings.selectAlswrh,
            subtitle: AppStrings.chooseSourceAlswrhWhichWantAdd,
            children: [
              DialogOptionTile(
                icon: Icons.photo_library_outlined,
                title: AppStrings.gallery,
                subtitle: AppStrings.selectImagesFromAlbumAlswr,
                onTap: () async {
                  Navigator.pop(context);
                  await cubit.pickSignupIdentityImage(
                    type: type,
                    source: SignupImageSource.gallery,
                  );
                },
              ),
              const SizedBox(height: 12),
              DialogOptionTile(
                icon: Icons.photo_camera_outlined,
                title: AppStrings.camera,
                subtitle: AppStrings.captureImageNewBalkamyra,
                onTap: () async {
                  Navigator.pop(context);
                  await cubit.pickSignupIdentityImage(
                    type: type,
                    source: SignupImageSource.camera,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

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

        return PopScope(
          canPop: _currentStep == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _goToDataStep();
          },
          child: Scaffold(
            appBar: AppBar(toolbarHeight: 0),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(
                    context,
                    AppStrings.signup,
                    onBack: _currentStep == 1 ? _goToDataStep : null,
                  ),
                  SizedBox(height: hi * 0.01),
                  const Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.025),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 33),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SignupStepper(currentStep: _currentStep),
                        const SizedBox(height: 24),
                        // Keep step 1 mounted so the form keeps its state.
                        Offstage(
                          offstage: _currentStep != 0,
                          child: _buildDataStep(state, cubit),
                        ),
                        if (_currentStep == 1)
                          _buildIdentityStep(context, state, cubit),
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

  Widget _buildDataStep(AuthState state, AuthCubit cubit) {
    return Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          ValidateWidget(
            validator: _validateKuwaitPhone,
            child: CustomTextFormField(
              label: AppStrings.phone,
              hint: AppStrings.phoneHint,
              keyboardType: TextInputType.phone,
              controller: phoneController,
              borderRadius: 8,
              maxLength: 8,
              textAlign: TextAlign.left,
              inputFormatters: [KuwaitPhoneInputFormatter()],
              prefixIcon: const _KuwaitPhonePrefix(),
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
          const SizedBox(height: 20),
          CustomButton(
            title: AppStrings.next,
            radius: 8,
            onTap: _goToIdentityStep,
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityStep(
    BuildContext context,
    AuthState state,
    AuthCubit cubit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ImageUploadPlaceholder(
          title: AppStrings.imageIdFront,
          image: state.frontIdentityImage,
          onTap:
              () => _showImageSourceDialog(
                context,
                SignupIdentityImageType.front,
              ),
          onRemove:
              () => cubit.removeSignupIdentityImage(
                SignupIdentityImageType.front,
              ),
        ),
        const SizedBox(height: 15),
        _ImageUploadPlaceholder(
          title: AppStrings.imageIdBack,
          image: state.backIdentityImage,
          onTap:
              () => _showImageSourceDialog(
                context,
                SignupIdentityImageType.back,
              ),
          onRemove:
              () => cubit.removeSignupIdentityImage(
                SignupIdentityImageType.back,
              ),
        ),
        const SizedBox(height: 15),
        _ImageUploadPlaceholder(
          title: AppStrings.imagePersonalMaId,
          image: state.personalIdentityImage,
          onTap:
              () => _showImageSourceDialog(
                context,
                SignupIdentityImageType.personalWithIdentity,
              ),
          onRemove:
              () => cubit.removeSignupIdentityImage(
                SignupIdentityImageType.personalWithIdentity,
              ),
        ),
        const SizedBox(height: 18),
        TermsAndPrivacyText(
          onPrivacyTap: () => ToWithFade(context, const PrivacyPolicyScreen()),
          onTermsTap: () => ToWithFade(context, const TermsOfServiceScreen()),
        ),
        const SizedBox(height: 20),
        CustomButton(
          title:
              state.registerStatus == AuthStatus.loading
                  ? true
                  : AppStrings.signup,
          radius: 8,
          onTap: () {
            if (state.registerStatus == AuthStatus.loading) return;
            cubit.signupFunction(
              phone: "+$_normalizedPhone",
              password: passwordController.text,
              name: nameController.text.trim(),
            );
          },
        ),
        const SizedBox(height: 10),
        CustomButton(
          title: AppStrings.previous,
          radius: 8,
          colorButton: AppColors.primary.withValues(alpha: 0.08),
          colorTitle: AppColors.primary,
          onTap: _goToDataStep,
        ),
      ],
    );
  }

  String? _validateKuwaitPhone(dynamic value) {
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      return AppStrings.requiredInput;
    }
    if (phone.contains(RegExp(r'\D'))) {
      return AppStrings.numberPhoneMustAnYhtwyOnNumbersFqt;
    }
    if (phone.length != 8) {
      return AppStrings.numberPhoneKuwaitiMustAnBeNumberNumbersWithoutPrefix;
    }
    if (phone.startsWith('0') || phone.startsWith('+')) {
      return AppStrings.aktbAlrqmWithoutZeroInStartWbdwn;
    }
    if (phone.startsWith(_kuwaitPrefix)) {
      return AppStrings.aktbAlrqmAlmhlyFqtWithoutMqdmhKuwaitNumber;
    }
    if (!RegExp(r'^[569]\d{7}$').hasMatch(phone)) {
      return AppStrings.kuwaitiPhoneMustStartWith569;
    }
    if (RegExp(r'^(\d)\1{7}$').hasMatch(phone)) {
      return AppStrings.numberPhoneNotValid;
    }
    const invalidSequences = {
      '12345678',
      '23456789',
      '87654321',
      '98765432',
      '55555555',
      '66666666',
      '99999999',
    };
    if (invalidSequences.contains(phone)) {
      return AppStrings.numberPhoneNotValid;
    }
    return null;
  }
}

class _SignupStepper extends StatelessWidget {
  final int currentStep;

  const _SignupStepper({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _SignupStepItem(
          number: 1,
          title: AppStrings.signupStepData,
          active: true,
          done: currentStep > 0,
        ),
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: currentStep > 0 ? AppColors.primary : AppColors.border,
          ),
        ),
        _SignupStepItem(
          number: 2,
          title: AppStrings.signupStepIdentity,
          active: currentStep >= 1,
          done: false,
        ),
      ],
    );
  }
}

class _SignupStepItem extends StatelessWidget {
  final int number;
  final String title;
  final bool active;
  final bool done;

  const _SignupStepItem({
    required this.number,
    required this.title,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.primary : AppColors.white,
            border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Center(
            child:
                done
                    ? const Icon(Icons.check, size: 16, color: AppColors.white)
                    : CustomText(
                      text: '$number',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? AppColors.white : AppColors.textSecondary,
                    ),
          ),
        ),
        const SizedBox(width: 6),
        CustomText(
          text: title,
          fontSize: 13,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          color: active ? AppColors.textPrimary : AppColors.textSecondary,
        ),
      ],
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
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        final itemHeight = constraints.maxWidth < 300 ? 58.0 : 64.0;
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
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
          child: Row(
            textDirection: TextDirection.rtl,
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
              const SizedBox(width: 2),
              Expanded(
                child: CustomText(
                  text: type.title,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
      case SignupAccountType.advertiser:
        return Icons.campaign_outlined;
    }
  }
}

class _ImageUploadPlaceholder extends StatelessWidget {
  final String title;
  final File? image;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _ImageUploadPlaceholder({
    required this.title,
    required this.image,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CustomText(
            text: title,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 145,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null)
                    Image.file(image!, fit: BoxFit.cover)
                  else
                    Center(
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.grey.shade300,
                        size: 34,
                      ),
                    ),
                  PositionedDirectional(
                    end: 12,
                    bottom: 12,
                    child:
                        image == null
                            ? _ImageActionBadge(
                              icon: Icons.add,
                              color: AppColors.primary,
                              onTap: onTap,
                            )
                            : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _ImageActionBadge(
                                  icon: Icons.delete_outline,
                                  color: AppColors.error,
                                  onTap: onRemove,
                                ),
                                const SizedBox(width: 8),
                                _ImageActionBadge(
                                  icon: Icons.edit_outlined,
                                  color: AppColors.primary,
                                  onTap: onTap,
                                ),
                              ],
                            ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ImageActionBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ImageActionBadge({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 18),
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
