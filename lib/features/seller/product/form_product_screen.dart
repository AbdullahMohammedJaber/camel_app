import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/feature_plan_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/app_text_field.dart';
import 'package:camel_market/features/seller/product/widget/category_dialog.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/feature_plan_bottom_sheet.dart';
import 'package:camel_market/features/seller/product/widget/product_action_section.dart';
import 'package:camel_market/features/seller/product/widget/product_breed_section.dart';
import 'package:camel_market/features/seller/product/widget/product_category_section.dart';
import 'package:camel_market/features/seller/product/widget/product_image_section.dart';
import 'package:camel_market/features/seller/product/widget/product_text_faild_section.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/enum.dart' show UserRoleNameX;
import 'package:camel_market/managment/category/category_cubit.dart';
import 'package:camel_market/managment/seller/product/product_cubit.dart';
import 'package:camel_market/managment/seller/product/product_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/storge/feature_plans_storage.dart';
import 'package:camel_market/util/widgets/custom_validation.dart';
import 'package:camel_market/util/permission_gate.dart';

class ProductFormView extends StatefulWidget {
  const ProductFormView({super.key});

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _priceController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ProductFormCubit>().state;
    _titleController = TextEditingController(text: state.title);
    _descriptionController = TextEditingController(text: state.description);
    _locationController = TextEditingController(text: state.location);
    _priceController = TextEditingController(text: state.price);
    _ageController = TextEditingController(text: state.age);
    _weightController = TextEditingController(text: state.weight);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.yrjaEnterValue(fieldName);
    }
    return null;
  }

  String? _numberValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.yrjaEnterValue(fieldName);
    }

    final number = double.tryParse(value.trim());
    if (number == null) {
      return AppStrings.valueMustAnBeNumberA(fieldName);
    }

    if (number < 0) {
      return AppStrings.valueMustAnBeGreaterFromAwEqualNumber(fieldName);
    }

    return null;
  }

  Future<void> _showImageSourceDialog(BuildContext context) async {
    final cubit = context.read<ProductFormCubit>();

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
                  await cubit.pickFromGallery();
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
                    message: AppStrings.cameraPermissionAdMessage,
                  );
                  if (!allowed) return;
                  await cubit.pickFromCamera();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitProduct(
    BuildContext context,
    ProductFormCubit cubit,
    ProductFormState state,
  ) async {
    if (state.isEditMode) {
      cubit.update(context);
      return;
    }

    final plans =
        FeaturePlansStorage.read(
          featureType: FeaturePlanType.productAdvertisement,
        ).where((plan) => plan.isActive && plan.id != null).toList();
    if (plans.isEmpty) {
      showMessage(AppStrings.noNoKhttMtahhLnshrProduct, value: false);
      return;
    }

    final selectedPlan = await showModalBottomSheet<FeaturePlan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FeaturePlanBottomSheet(plans: plans),
    );

    if (selectedPlan == null || !context.mounted) return;
    cubit.submit(context, planId: selectedPlan.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductFormCubit, ProductFormState>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = context.read<ProductFormCubit>();
        // In edit mode only the description and price can be changed.
        final locked = state.isEditMode;

        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                arrowLift(
                  context,
                  state.mode == ProductFormMode.edit
                      ? AppStrings.tadylProduct
                      : AppStrings.addProduct,
                ),
                SizedBox(height: hi * 0.01),
                const Divider(thickness: 1, color: AppColors.border),
                const SizedBox(height: 24),
                ProductImagesSection(
                  images: state.images,
                  oldImages: state.oldImages,
                  readOnly: locked,
                  onDelete: (index) => cubit.removeImage(index: index),
                  onTap: () => _showImageSourceDialog(context),
                ),
                const SizedBox(height: 24),
                ProductTextFieldSection(
                  title: AppStrings.nameProduct,
                  child: AppTextField(
                    controller: _titleController,
                    hint: AppStrings.enterNameProduct,
                    enabled: !locked,
                    validator:
                        locked
                            ? null
                            : (value) => _requiredValidator(
                              value,
                              AppStrings.nameProduct,
                            ),
                    onChanged: cubit.updateTitle,
                  ),
                ),
                const SizedBox(height: 22),
                ProductTextFieldSection(
                  title: AppStrings.description,
                  child: AppTextField(
                    controller: _descriptionController,
                    hint: AppStrings.aktbWsfTfsylyLlmntj,
                    maxLines: 5,
                    validator:
                        (value) =>
                            _requiredValidator(value, AppStrings.wsfProduct),
                    onChanged: cubit.updateDescription,
                  ),
                ),
                const SizedBox(height: 22),
                ValidateWidget(
                  validator: (value) {
                    if (locked) return null;
                    if ((state.selectedCategory.categoryName ?? '').isEmpty) {
                      return AppStrings.alrjaSelectCategory;
                    }
                    return null;
                  },
                  child: ProductCategorySection(
                    selectedCategory: state.selectedCategory.categoryName ?? '',
                    readOnly: locked,
                    onTap:
                        () => showDialog(
                          context: context,
                          builder: (_) {
                            return BlocProvider.value(
                              value: context.read<CategoryCubit>(),
                              child: CategoryDialog(
                                circleGrid: true,
                                selectedId: state.selectedCategory.id,
                                // Customers: the regular categories request
                                // (no active-package condition). Sellers:
                                // only categories open for their package.
                                hasActivePackage:
                                    (HelperAuth()
                                                .getUser()
                                                ?.data
                                                ?.role
                                                .isCustomerRole ??
                                            false)
                                        ? null
                                        : true,
                                onSelected: (category) {
                                  context
                                      .read<ProductFormCubit>()
                                      .updateCategory(category);
                                },
                              ),
                            );
                          },
                        ),
                  ),
                ),
                const SizedBox(height: 22),
                ProductBreedSection(
                  selectedBreed: state.selectedBreed.breedName ?? '',
                  readOnly: locked,
                  onBreedSelected: (value) {
                    context.read<ProductFormCubit>().updateBreed(value);
                  },
                ),
                const SizedBox(height: 22),
                ProductTextFieldSection(
                  title: AppStrings.location2,
                  child: AppTextField(
                    controller: _locationController,
                    hint: AppStrings.adkhlAlanwanBaltfsylAlmdynhAlmntqh,
                    enabled: !locked,
                    validator:
                        locked
                            ? null
                            : (value) =>
                                _requiredValidator(value, AppStrings.location2),
                    onChanged: cubit.updateLocation,
                  ),
                ),
                const SizedBox(height: 22),
                ProductTextFieldSection(
                  title: AppStrings.alsar,
                  child: AppTextField(
                    controller: _priceController,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    validator:
                        (value) => _numberValidator(value, AppStrings.alsar),
                    onChanged: cubit.updatePrice,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: ProductTextFieldSection(
                        title: AppStrings.age,
                        child: AppTextField(
                          controller: _ageController,
                          hint: AppStrings.enterAge,
                          enabled: !locked,
                          validator:
                              locked
                                  ? null
                                  : (value) =>
                                      _requiredValidator(value, AppStrings.age),
                          onChanged: cubit.updateAge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ProductTextFieldSection(
                        title: AppStrings.weightApproxKg,
                        child: AppTextField(
                          controller: _weightController,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          enabled: !locked,
                          validator:
                              locked
                                  ? null
                                  : (value) => _numberValidator(
                                    value,
                                    AppStrings.weightApprox,
                                  ),
                          onChanged: cubit.updateWeight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                ProductActionsSection(
                  submitText: state.submitButtonText,
                  isLoading: state.isSubmitting,
                  submitButtonColor:
                      state.isEditMode ? AppColors.success : AppColors.primary,
                  onSubmit: () {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState!.validate()) {
                      _submitProduct(context, cubit, state);
                    }
                  },
                  onCancel: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
