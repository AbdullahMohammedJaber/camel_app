import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camel_market/core/data/response/home/data_seller_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/app_text_field.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/permission_gate.dart';

class EditStoreOwnerProfileScreen extends StatefulWidget {
  final Data data;

  const EditStoreOwnerProfileScreen({super.key, required this.data});

  @override
  State<EditStoreOwnerProfileScreen> createState() =>
      _EditStoreOwnerProfileScreenState();
}

class _EditStoreOwnerProfileScreenState
    extends State<EditStoreOwnerProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _storeNameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _locationController;
  late final TextEditingController _cityController;
  late final TextEditingController _mapLinkController;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  File? _logoFile;
  File? _coverFile;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _value(widget.data.fullName));
    _storeNameController = TextEditingController(
      text: _value(widget.data.storeName),
    );
    _descriptionController = TextEditingController(
      text: _value(widget.data.description),
    );
    _phoneController = TextEditingController(
      text: _value(widget.data.whatsappNumber ?? widget.data.phone),
    );
    _emailController = TextEditingController(text: _value(widget.data.email));
    _locationController = TextEditingController(
      text: _value(widget.data.storeAddress),
    );
    _cityController = TextEditingController(
      text: _value(widget.data.storeCity),
    );
    _mapLinkController = TextEditingController(
      text: _value(widget.data.storeMap),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _storeNameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _cityController.dispose();
    _mapLinkController.dispose();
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
                _EditProfileField(
                  label: AppStrings.storeNameLabel,
                  hint: AppStrings.storeNameLabel,
                  controller: _storeNameController,
                  validator:
                      (value) =>
                          _requiredValidator(value, AppStrings.storeNameLabel),
                ),
                _EditProfileField(
                  label: AppStrings.description,
                  hint: AppStrings.description,
                  controller: _descriptionController,
                  maxLines: 5,
                  validator:
                      (value) =>
                          _requiredValidator(value, AppStrings.description),
                ),
                _EditProfileField(
                  label: AppStrings.phoneNumber,
                  hint: AppStrings.phoneNumber,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator:
                      (value) =>
                          _requiredValidator(value, AppStrings.phoneNumber),
                ),
                _EditProfileField(
                  label: AppStrings.email,
                  hint: AppStrings.email,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
                _EditProfileField(
                  label: AppStrings.location2,
                  hint: AppStrings.location2,
                  controller: _locationController,
                  validator:
                      (value) =>
                          _requiredValidator(value, AppStrings.location2),
                ),
                _EditProfileField(
                  label: AppStrings.city,
                  hint: AppStrings.city,
                  controller: _cityController,
                  validator:
                      (value) => _requiredValidator(value, AppStrings.city),
                ),
                _EditProfileField(
                  label: AppStrings.googleMapLink,
                  hint: AppStrings.googleMapLink,
                  controller: _mapLinkController,
                  keyboardType: TextInputType.url,
                  validator:
                      (value) =>
                          _requiredValidator(value, AppStrings.googleMapLink),
                ),
                _ProfileFilePicker(
                  title: AppStrings.storeLogo,
                  selectedFile: _logoFile,
                  oldImage: _value(widget.data.logo),
                  onTap: () => _showImageSourceSheet(_ProfileImageTarget.logo),
                  onDelete: () {
                    setState(() {
                      _logoFile = null;
                    });
                  },
                ),
                _ProfileFilePicker(
                  title: AppStrings.coverImage,
                  selectedFile: _coverFile,
                  oldImage: _value(widget.data.coverImage),
                  onTap: () => _showImageSourceSheet(_ProfileImageTarget.cover),
                  onDelete: () {
                    setState(() {
                      _coverFile = null;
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

  String? _emailValidator(String? value) {
    final requiredError = _requiredValidator(value, AppStrings.email);
    if (requiredError != null) return requiredError;

    final email = value!.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return AppStrings.emailNotValid;
    }
    return null;
  }

  Future<void> _showImageSourceSheet(_ProfileImageTarget target) async {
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
                await _pickImage(target, ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
            DialogOptionTile(
              icon: Icons.photo_camera_outlined,
              title: AppStrings.camera,
              subtitle: AppStrings.captureImageNewBalkamyra,
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(target, ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(
    _ProfileImageTarget target,
    ImageSource source,
  ) async {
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
      switch (target) {
        case _ProfileImageTarget.logo:
          _logoFile = File(picked.path);
          break;
        case _ProfileImageTarget.cover:
          _coverFile = File(picked.path);
          break;
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final hasLogo = _logoFile != null || _value(widget.data.logo).isNotEmpty;
    if (!hasLogo) {
      showMessage(
        AppStrings.yrjaEnterValue(AppStrings.storeLogo),
        value: false,
      );
      return;
    }

    final hasCover =
        _coverFile != null || _value(widget.data.coverImage).isNotEmpty;
    if (!hasCover) {
      showMessage(
        AppStrings.yrjaEnterValue(AppStrings.coverImage),
        value: false,
      );
      return;
    }

    final userId = HelperAuth().getUser()?.data?.userId ?? widget.data.userId;
    if (userId == null || userId.trim().isEmpty) {
      showMessage(AppStrings.error_try, value: false);
      return;
    }

    final requestData = <String, dynamic>{
      'Full_Name': _nameController.text.trim(),
      'Store_Name': _storeNameController.text.trim(),
      'Description': _descriptionController.text.trim(),
      'Whatsapp_Number': _phoneController.text.trim(),
      'Profile_Email': _emailController.text.trim(),
      'Address': _locationController.text.trim(),
      'City': _cityController.text.trim(),
      'Google_Map_Link': _mapLinkController.text.trim(),
    };

    final requestFiles = <String, File>{
      if (_logoFile != null) 'Logo': _logoFile!,
      if (_coverFile != null) 'Cover_Image': _coverFile!,
    };

    if (!mounted) return;
    await context.read<HomeSellerCubit>().updateBusinessProfile(
      context: context,
      userId: userId,
      data: requestData,
      files: requestFiles,
    );
  }
}

enum _ProfileImageTarget { logo, cover }

class _EditProfileField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _EditProfileField({
    required this.label,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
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
            maxLines: maxLines,
            keyboardType: keyboardType,
            textAlign: TextAlign.start,
            validator: validator,
          ),
        ],
      ),
    );
  }
}

class _ProfileFilePicker extends StatelessWidget {
  final String title;
  final File? selectedFile;
  final String oldImage;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ProfileFilePicker({
    required this.title,
    required this.selectedFile,
    required this.oldImage,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final oldImageUrl = _storeImageUrl(oldImage);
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

  static String? _storeImageUrl(String image) {
    final trimmed = image.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return AppAssets.parseImageStoreUrl(trimmed);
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
