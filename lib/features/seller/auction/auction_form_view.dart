import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/feature_plan_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/auction/widget/auction_actions_section.dart';
import 'package:camel_market/features/seller/auction/widget/auction_images_section.dart';
import 'package:camel_market/features/seller/auction/widget/auction_text_field_section.dart';
import 'package:camel_market/features/seller/product/widget/app_text_field.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/feature_plan_bottom_sheet.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/seller/auction/auction_form_cubit.dart';
import 'package:camel_market/managment/seller/auction/auction_form_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/storge/feature_plans_storage.dart';
import 'package:camel_market/util/permission_gate.dart';

class AuctionFormView extends StatefulWidget {
  const AuctionFormView({super.key});

  @override
  State<AuctionFormView> createState() => _AuctionFormViewState();
}

class _AuctionFormViewState extends State<AuctionFormView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _addressController;

  late final TextEditingController _descriptionController;
  late final TextEditingController _startingPriceController;
  late final TextEditingController _minimumBidIncrementController;

  @override
  void initState() {
    super.initState();
    final state = context.read<AuctionFormCubit>().state;
    _addressController = TextEditingController(text: state.address);
    _titleController = TextEditingController(text: state.title);
    _descriptionController = TextEditingController(text: state.description);
    _startingPriceController = TextEditingController(text: state.startingPrice);
    _minimumBidIncrementController = TextEditingController(
      text: state.minimumBidIncrement,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _startingPriceController.dispose();
    _minimumBidIncrementController.dispose();

    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? AppStrings.required : null;

  String? _number(String? v) {
    if (v == null || v.trim().isEmpty) return AppStrings.required;
    final n = double.tryParse(v);
    return n == null || n < 0 ? AppStrings.numberNotValid : null;
  }

  Future<void> _showImageSourceDialog(BuildContext context) async {
    final cubit = context.read<AuctionFormCubit>();

    if (cubit.state.images.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.alhdAlaqsaNumberImages)),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return BlocProvider.value(
          value: cubit,
          child: SelectionBottomSheet(
            title: AppStrings.selectAlswrh,
            subtitle: AppStrings.chooseSourceAlswrh,
            children: [
              DialogOptionTile(
                icon: Icons.photo_library_outlined,
                title: AppStrings.gallery,
                subtitle: AppStrings.selectImage,
                onTap: () {
                  Navigator.pop(context);
                  cubit.selectGallery();
                },
              ),
              const SizedBox(height: 12),
              DialogOptionTile(
                icon: Icons.photo_camera_outlined,
                title: AppStrings.camera,
                subtitle: AppStrings.captureImage2,
                onTap: () async {
                  Navigator.pop(context);
                  final allowed = await PermissionGate.camera(
                    context,
                    message: AppStrings.cameraPermissionAdMessage,
                  );
                  if (!allowed) return;
                  cubit.selectCamera();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitAuction(
    BuildContext context,
    AuctionFormCubit cubit,
  ) async {
    final plans =
        FeaturePlansStorage.read(
          featureType: FeaturePlanType.auction,
        ).where((plan) => plan.isActive && plan.id != null).toList();

    if (plans.isEmpty) {
      showMessage('لا توجد خطط متاحة لنشر المزاد', value: false);
      return;
    }

    final selectedPlan = await showModalBottomSheet<FeaturePlan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => FeaturePlanBottomSheet(
            plans: plans,
            costTitle: 'تكلفة نشر المزاد',
          ),
    );

    if (selectedPlan == null || !context.mounted) return;
    cubit.submit(context, planId: selectedPlan.id);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<AuctionFormCubit, AuctionFormState>(
        listener: (context, state) {},
        builder: (context, state) {
          final cubit = context.read<AuctionFormCubit>();

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  arrowLift(context, AppStrings.addMzadJdyd),
                  SizedBox(height: hi * 0.01),
                  Divider(color: AppColors.border),

                  AuctionImagesSection(
                    images: state.images,
                    onTap: () => _showImageSourceDialog(context),
                    onDelete: (index) => cubit.removeImage(index),
                  ),
                  const SizedBox(height: 24),

                  AuctionTextFieldSection(
                    title: AppStrings.nameAuction,
                    child: AppTextField(
                      controller: _titleController,
                      hint: AppStrings.enterNameAuction,
                      validator: _required,
                      onChanged: cubit.updateTitle,
                    ),
                  ),

                  const SizedBox(height: 22),
                  AuctionTextFieldSection(
                    title: AppStrings.title,
                    child: AppTextField(
                      controller: _addressController,
                      hint: AppStrings.enterTitleAuction,
                      validator: _required,
                      onChanged: cubit.updateAddress,
                    ),
                  ),

                  const SizedBox(height: 22),
                  AuctionTextFieldSection(
                    title: AppStrings.description,
                    child: AppTextField(
                      controller: _descriptionController,
                      hint: AppStrings.aktbWsf,
                      maxLines: 5,
                      validator: _required,
                      onChanged: cubit.updateDescription,
                    ),
                  ),

                  const SizedBox(height: 22),

                  AuctionTextFieldSection(
                    title: AppStrings.alsarInitial,
                    child: AppTextField(
                      controller: _startingPriceController,
                      hint: '0',
                      keyboardType: TextInputType.number,
                      validator: _number,
                      onChanged: cubit.updateStartingPrice,
                    ),
                  ),

                  const SizedBox(height: 22),

                  AuctionTextFieldSection(
                    title: AppStrings.alhdMinimumBid,
                    child: AppTextField(
                      controller: _minimumBidIncrementController,
                      hint: '0',
                      keyboardType: TextInputType.number,
                      validator: _number,
                      onChanged: cubit.updateMinimumBidIncrement,
                    ),
                  ),

                  const SizedBox(height: 22),

                  AuctionActionsSection(
                    isLoading: state.isSubmitting,
                    onSubmit: () async {
                      FocusScope.of(context).unfocus();

                      if (_formKey.currentState!.validate()) {
                        await _submitAuction(context, cubit);
                      }
                    },
                    onCancel: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
