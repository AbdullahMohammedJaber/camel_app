import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/account_rejected_screen.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/auth/auth_cubit.dart';
import 'package:camel_market/managment/auth/auth_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/permission_gate.dart';

class AccountUpdateVerificationFilesScreen extends StatefulWidget {
  final String? rejectionReason;

  /// true (default): after a successful upload log out and open the
  /// "under review" screen. false: keep the user logged in and close the form
  /// (used when opened from inside the app, e.g. before adding an auction).
  final bool logoutOnSuccess;

  /// false: hide the rejection reason (first-time upload, nothing rejected).
  final bool showRejectionReason;

  const AccountUpdateVerificationFilesScreen({
    super.key,
    this.rejectionReason,
    this.logoutOnSuccess = true,
    this.showRejectionReason = true,
  });

  @override
  State<AccountUpdateVerificationFilesScreen> createState() =>
      _AccountUpdateVerificationFilesScreenState();
}

class _AccountUpdateVerificationFilesScreenState
    extends State<AccountUpdateVerificationFilesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().clearVerificationImages();
    });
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
                  final allowed = await PermissionGate.camera(
                    context,
                    message: AppStrings.cameraPermissionIdentityMessage,
                  );
                  if (!allowed) return;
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0),
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final cubit = context.read<AuthCubit>();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: hi * 0.02),
                  arrowLift(context, AppStrings.verifyAccount),
                  SizedBox(height: hi * 0.01),
                  const Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.025),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 33),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _VerificationImagePicker(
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
                        _VerificationImagePicker(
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
                        _VerificationImagePicker(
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
                        if (widget.showRejectionReason) ...[
                          const SizedBox(height: 15),
                          AccountRejectionReasonText(
                            reason: widget.rejectionReason,
                          ),
                        ],
                        const SizedBox(height: 24),
                        CustomButton(
                          title:
                              state.updateVerificationFilesStatus ==
                                      AuthStatus.loading
                                  ? true
                                  : AppStrings.send,
                          radius: 8,
                          onTap:
                              state.updateVerificationFilesStatus ==
                                      AuthStatus.loading
                                  ? null
                                  : () => cubit.updateVerificationFiles(
                                    logoutOnSuccess: widget.logoutOnSuccess,
                                  ),
                        ),
                        SizedBox(height: hi * 0.06),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VerificationImagePicker extends StatelessWidget {
  final String title;
  final File? image;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _VerificationImagePicker({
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
