import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camel_market/core/data/response/customer/customer_profile_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/app_text_field.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/managment/customer/profile/customer_profile_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/permission_gate.dart';

class EditCustomerProfileScreen extends StatefulWidget {
  final CustomerProfileData data;

  const EditCustomerProfileScreen({super.key, required this.data});

  @override
  State<EditCustomerProfileScreen> createState() =>
      _EditCustomerProfileScreenState();
}

class _EditCustomerProfileScreenState extends State<EditCustomerProfileScreen> {
  late final TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  File? _profileImageFile;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _value(widget.data.fullName));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        toolbarHeight: 70,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: arrowLift(context, AppStrings.editInformation),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(27, 20, 27, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EditProfileField(
                  label: AppStrings.name,
                  hint: AppStrings.name,
                  controller: _nameController,
                  validator:
                      (value) => _requiredValidator(value, AppStrings.name),
                ),
                _CustomerProfileImagePicker(
                  title: 'الصورة الشخصية',
                  selectedFile: _profileImageFile,
                  oldImage: _value(widget.data.profileImage),
                  onTap: _showImageSourceSheet,
                  onDelete: () {
                    setState(() {
                      _profileImageFile = null;
                    });
                  },
                ),
                const SizedBox(height: 6),
                CustomButton(
                  title: AppStrings.hfzChanges,
                  heightButton: 50,
                  radius: 8,
                  sizeTitle: 16,
                  fontWeight: FontWeight.w800,
                  colorButton: AppColors.primary,
                  onTap: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _value(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.yrjaEnterValue(fieldName);
    }
    return null;
  }

  Future<void> _showImageSourceSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return SelectionBottomSheet(
          title: AppStrings.selectAlswrh,
          subtitle: AppStrings.chooseSourceAlswrhWhichWantAdd,
          children: [
            DialogOptionTile(
              icon: Icons.photo_library_outlined,
              title: AppStrings.gallery,
              subtitle: AppStrings.selectImagesFromAlbumAlswr,
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
            DialogOptionTile(
              icon: Icons.photo_camera_outlined,
              title: AppStrings.camera,
              subtitle: AppStrings.captureImageNewBalkamyra,
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final allowed = await PermissionGate.camera(
        context,
        message: AppStrings.cameraPermissionProfileMessage,
      );
      if (!allowed) return;
    }
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return;

    setState(() {
      _profileImageFile = File(picked.path);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final requestData = <String, dynamic>{
      'FullName': _nameController.text.trim(),
    };
    final requestFiles = <String, File>{
      if (_profileImageFile != null) 'ProfileImage': _profileImageFile!,
    };

    await context.read<CustomerProfileCubit>().updateMyProfile(
      context: context,
      data: requestData,
      files: requestFiles,
    );
  }
}

class _EditProfileField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const _EditProfileField({
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: label,
            color: const Color(0xff444444),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: controller,
            hint: hint,
            textAlign: TextAlign.start,
            validator: validator,
          ),
        ],
      ),
    );
  }
}

class _CustomerProfileImagePicker extends StatelessWidget {
  final String title;
  final File? selectedFile;
  final String oldImage;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CustomerProfileImagePicker({
    required this.title,
    required this.selectedFile,
    required this.oldImage,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final oldImageUrl = _profileImageUrl(oldImage);
    final hasOldImage = oldImageUrl != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            color: const Color(0xff444444),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onTap,
            child: Container(
              height: 126,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE7E7E7)),
              ),
              child:
                  selectedFile != null || hasOldImage
                      ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child:
                                selectedFile != null
                                    ? Image.file(
                                      selectedFile!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                    : Image.network(
                                      oldImageUrl!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              _FilePickerPlaceholder(title),
                                    ),
                          ),
                          if (selectedFile != null)
                            PositionedDirectional(
                              top: 8,
                              end: 8,
                              child: GestureDetector(
                                onTap: onDelete,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )
                      : _FilePickerPlaceholder(title),
            ),
          ),
        ],
      ),
    );
  }

  static String? _profileImageUrl(String image) {
    final trimmed = image.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return AppAssets.parseImageUrl(trimmed);
  }
}

class _FilePickerPlaceholder extends StatelessWidget {
  final String title;

  const _FilePickerPlaceholder(this.title);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 34,
                color: Color(0xFFC7C7C7),
              ),
              PositionedDirectional(
                end: 9,
                bottom: 9,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.add, size: 12, color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        CustomText(
          text: AppStrings.chooseFileValue(title),
          color: AppColors.black,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
