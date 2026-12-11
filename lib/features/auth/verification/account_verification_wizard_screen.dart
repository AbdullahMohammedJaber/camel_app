import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/core/data/response/auth/subscription_plan_response.dart';
import 'package:camel_market/core/data/response/auth/verification_data_response.dart';
import 'package:camel_market/features/auth/subscription_payment_confirm_screen.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/dialog_option_tile.dart';
import 'package:camel_market/features/seller/product/widget/selection_bottom_sheet.dart';
import 'package:camel_market/managment/auth/verification/verification_cubit.dart';
import 'package:camel_market/managment/auth/verification/verification_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/permission_gate.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/error_screen.dart';
import 'package:image_picker/image_picker.dart';

/// Account verification wizard:
/// plan → identity images → (business documents) → payment.
///
/// Edit mode ([AccountVerificationWizardScreen.edit], from the profile):
/// identity images → (business documents) → Auth/UpdateVerificationFiles.
class AccountVerificationWizardScreen extends StatelessWidget {
  /// Data already completed on the server (prefilled in the wizard).
  final VerificationData? existing;

  /// Current subscription (edit mode: its plan is sent as PlanId).
  final CurrentSubscription? subscription;
  final bool editMode;

  const AccountVerificationWizardScreen({super.key, this.existing})
    : subscription = null,
      editMode = false;

  /// View the submitted files and replace them.
  const AccountVerificationWizardScreen.edit({
    super.key,
    required VerificationData this.existing,
    this.subscription,
  }) : editMode = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) => VerificationCubit(
            existing: existing,
            subscription: subscription,
            editMode: editMode,
          ),
      child: const _WizardView(),
    );
  }
}

class _WizardView extends StatelessWidget {
  const _WizardView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerificationCubit>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocListener<VerificationCubit, VerificationState>(
        listenWhen: (p, c) => p.submitStatus != c.submitStatus,
        listener: _onSubmitChanged,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (!cubit.back()) Navigator.of(context).pop();
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.white),
            body: SafeArea(
              child: BlocBuilder<VerificationCubit, VerificationState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      arrowLift(
                        context,
                        state.isEditMode
                            ? AppStrings.verificationFiles
                            : AppStrings.verifyAccount,
                        onBack: () {
                          if (!cubit.back()) Navigator.of(context).pop();
                        },
                      ),
                      const Divider(color: AppColors.border, thickness: 1),
                      const SizedBox(height: 8),
                      // A single step (edit mode, customer) needs no stepper.
                      if (state.steps.length > 1)
                        _AnimatedStepper(
                          steps: state.steps,
                          current: state.currentStep,
                        ),
                      const SizedBox(height: 8),
                      Expanded(child: _StepBody(state: state)),
                      _BottomBar(state: state),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSubmitChanged(BuildContext context, VerificationState state) {
    if (state.submitStatus == VerificationLoad.error) {
      showMessage(state.errorMessage ?? AppStrings.noInternet, value: false);
      return;
    }
    if (state.submitStatus != VerificationLoad.success) return;

    // Edit mode: files updated → back to the profile.
    if (state.isEditMode) {
      showMessage(AppStrings.doneHfzChangesBnjah, value: true);
      Navigator.of(context).pop();
      return;
    }

    final subscriptionId = state.subscriptionId;
    final plan = state.paymentPlan ?? state.selectedPlan;
    if (subscriptionId == null || plan == null) {
      // No reference returned → request submitted and pending review.
      showMessage(AppStrings.verificationSubmitted, value: true);
      Navigator.of(context).pop();
      return;
    }

    // Payment confirmation (optional coupon) →
    // Payments/CreateSubscriptionPayment { subscriptionId, coupon_Code? } →
    // payment url (webview).
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder:
            (_) => SubscriptionPaymentConfirmScreen(
              plan: plan,
              subscriptionId: subscriptionId,
              logoutOnSuccess: false,
              onPaymentSuccess:
                  () => showMessage(
                    AppStrings.verificationSubmitted,
                    value: true,
                  ),
            ),
      ),
    );
  }
}

// ═════════════════════════ Stepper ═════════════════════════

class _AnimatedStepper extends StatelessWidget {
  final List<VerificationStep> steps;
  final int current;

  const _AnimatedStepper({required this.steps, required this.current});

  static const _duration = Duration(milliseconds: 450);

  String _label(VerificationStep step) {
    switch (step) {
      case VerificationStep.plan:
        return AppStrings.stepChoosePlan;
      case VerificationStep.identity:
        return AppStrings.stepIdentity;
      case VerificationStep.business:
        return AppStrings.stepBusiness;
    }
  }

  IconData _icon(VerificationStep step) {
    switch (step) {
      case VerificationStep.plan:
        return Icons.workspace_premium_outlined;
      case VerificationStep.identity:
        return Icons.badge_outlined;
      case VerificationStep.business:
        return Icons.business_center_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < steps.length; i++) {
      children.add(
        _StepDot(
          index: i,
          current: current,
          icon: _icon(steps[i]),
          label: _label(steps[i]),
        ),
      );
      if (i < steps.length - 1) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: _Connector(filled: i < current),
            ),
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final int index;
  final int current;
  final IconData icon;
  final String label;

  const _StepDot({
    required this.index,
    required this.current,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = index < current;
    final isActive = index == current;
    final highlighted = isDone || isActive;

    return SizedBox(
      width: 74,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: isActive ? 1.12 : 1,
            duration: _AnimatedStepper._duration,
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: _AnimatedStepper._duration,
              curve: Curves.easeOutCubic,
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: highlighted ? AppColors.primary : Colors.white,
                border: Border.all(
                  color: highlighted ? AppColors.primary : AppColors.border,
                  width: 1.5,
                ),
                boxShadow: [
                  if (isActive)
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder:
                    (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isDone ? Icons.check_rounded : icon,
                  key: ValueKey(isDone),
                  size: 20,
                  color: highlighted ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedDefaultTextStyle(
            duration: _AnimatedStepper._duration,
            style: TextStyle(
              fontFamily: DefaultTextStyle.of(context).style.fontFamily,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              color:
                  highlighted ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            child: Text(label, textAlign: TextAlign.center, maxLines: 1),
          ),
        ],
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  final bool filled;

  const _Connector({required this.filled});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(3),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: filled ? 1 : 0),
        duration: _AnimatedStepper._duration,
        curve: Curves.easeInOutCubic,
        builder:
            (_, value, __) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
      ),
    );
  }
}

// ═════════════════════════ Body ═════════════════════════

class _StepBody extends StatelessWidget {
  final VerificationState state;

  const _StepBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final direction = state.direction.toDouble();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        // RTL: moving forward slides the new step in from the left.
        final offset = Tween<Offset>(
          begin: Offset(-0.25 * direction, 0),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      layoutBuilder:
          (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, if (current != null) current],
          ),
      child: KeyedSubtree(
        key: ValueKey(state.step),
        child: _buildStep(context),
      ),
    );
  }

  Widget _buildStep(BuildContext context) {
    switch (state.step) {
      case VerificationStep.plan:
        return _PlanStep(state: state);
      case VerificationStep.identity:
        return _IdentityStep(state: state);
      case VerificationStep.business:
        return _BusinessStep(state: state);
    }
  }
}

class _StepScroll extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _StepScroll({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: title,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 6),
          CustomText(
            text: subtitle,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            textAlign: TextAlign.start,
            overflow: TextOverflow.visible,
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

/// Fades + slides children in one after another.
class _StaggeredItem extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredItem({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 110),
      curve: Curves.easeOutCubic,
      builder:
          (_, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - value)),
              child: child,
            ),
          ),
      child: child,
    );
  }
}

// ───────────── Step 1: plan ─────────────

class _PlanStep extends StatelessWidget {
  final VerificationState state;

  const _PlanStep({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerificationCubit>();

    if (state.plansStatus == VerificationLoad.loading ||
        state.plansStatus == VerificationLoad.initial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (state.plansStatus == VerificationLoad.error) {
      return AppErrorWidget(
        message: state.errorMessage,
        onRetry: cubit.loadPlans,
      );
    }
    if (state.plans.isEmpty) {
      return AppErrorWidget(
        message: AppStrings.noPlansAvailable,
        onRetry: cubit.loadPlans,
      );
    }

    return _StepScroll(
      title: AppStrings.stepChoosePlan,
      subtitle: AppStrings.choosePlanSubtitle,
      children: [
        for (var i = 0; i < state.plans.length; i++)
          _StaggeredItem(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _PlanCard(
                plan: state.plans[i],
                selected: identical(state.selectedPlan, state.plans[i]),
                onTap: () => cubit.selectPlan(state.plans[i]),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.98,
        duration: const Duration(milliseconds: 250),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFAF7F2) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.8 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: selected ? 0.08 : 0.03),
                blurRadius: selected ? 18 : 8,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.workspace_premium_outlined,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: plan.title,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      textAlign: TextAlign.start,
                    ),
                    if (plan.description != null &&
                        plan.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      CustomText(
                        text: plan.description!,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.visible,
                      ),
                    ],
                    if (plan.priceText.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      CustomText(
                        text: plan.priceText,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder:
                      (child, a) => ScaleTransition(scale: a, child: child),
                  child:
                      selected
                          ? const Icon(
                            Icons.check_rounded,
                            key: ValueKey('on'),
                            size: 16,
                            color: Colors.white,
                          )
                          : const SizedBox(key: ValueKey('off')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────── Step 2: identity ─────────────

class _IdentityStep extends StatelessWidget {
  final VerificationState state;

  const _IdentityStep({required this.state});

  @override
  Widget build(BuildContext context) {
    const items = [
      (VerificationFileType.frontIdentity, AppStrings.imageIdFront),
      (VerificationFileType.backIdentity, AppStrings.imageIdBack),
      (VerificationFileType.selfieWithIdentity, AppStrings.imagePersonalMaId),
    ];

    return _StepScroll(
      title: AppStrings.stepIdentity,
      subtitle:
          state.isReadOnly
              ? AppStrings.verificationFilesReadOnly
              : state.isEditMode
              ? AppStrings.editIdentitySubtitle
              : AppStrings.identitySubtitle,
      children: [
        for (var i = 0; i < items.length; i++)
          _StaggeredItem(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _FileTile(
                title: items[i].$2,
                type: items[i].$1,
                file: state.files[items[i].$1],
                remoteUrl: state.remoteFiles[items[i].$1],
                allowDocuments: false,
                readOnly: state.isReadOnly,
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────── Step 3: business ─────────────

class _BusinessStep extends StatefulWidget {
  final VerificationState state;

  const _BusinessStep({required this.state});

  @override
  State<_BusinessStep> createState() => _BusinessStepState();
}

class _BusinessStepState extends State<_BusinessStep> {
  late final TextEditingController _companyController = TextEditingController(
    text: widget.state.companyName,
  );

  @override
  void dispose() {
    _companyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerificationCubit>();
    const docs = [
      (VerificationFileType.commercialLicense, AppStrings.commercialLicense),
      (
        VerificationFileType.articlesOfAssociation,
        AppStrings.articlesOfAssociation,
      ),
      (
        VerificationFileType.beneficialOwners,
        AppStrings.beneficialOwnersDocument,
      ),
    ];

    return _StepScroll(
      title: AppStrings.stepBusiness,
      subtitle:
          widget.state.isReadOnly
              ? AppStrings.verificationFilesReadOnly
              : widget.state.isEditMode
              ? AppStrings.editBusinessSubtitle
              : AppStrings.businessSubtitle,
      children: [
        _StaggeredItem(
          index: 0,
          child: CustomTextFormField(
            controller: _companyController,
            readOnly: widget.state.isReadOnly,
            label: AppStrings.companyName,
            hint: AppStrings.enterCompanyName,
            textInputAction: TextInputAction.done,
            borderRadius: 10,
            prefixIcon: const Icon(
              Icons.apartment_outlined,
              color: AppColors.primary,
            ),
            onChanged: cubit.setCompanyName,
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < docs.length; i++)
          _StaggeredItem(
            index: i + 1,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _FileTile(
                title: docs[i].$2,
                type: docs[i].$1,
                file: widget.state.files[docs[i].$1],
                remoteUrl: widget.state.remoteFiles[docs[i].$1],
                allowDocuments: true,
                readOnly: widget.state.isReadOnly,
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────── File tile ─────────────

class _FileTile extends StatelessWidget {
  final String title;
  final VerificationFileType type;
  final File? file;

  /// Already uploaded file (domain + path), shown when nothing was picked.
  final String? remoteUrl;
  final bool allowDocuments;

  /// View only (`canEdit != true`): no picking, replacing or removing.
  final bool readOnly;

  const _FileTile({
    required this.title,
    required this.type,
    required this.file,
    required this.allowDocuments,
    this.remoteUrl,
    this.readOnly = false,
  });

  /// Local path or remote url currently displayed.
  String? get _source => file?.path ?? remoteUrl;

  bool get _hasContent => _source != null;

  bool get _isPdf =>
      _source?.toLowerCase().split('?').first.endsWith('.pdf') ?? false;

  String get _fileName => _source!.split(RegExp(r'[\\/]')).last;

  Widget _preview() {
    if (_isPdf) return _PdfContent(name: _fileName);
    if (file != null) return Image.file(file!, fit: BoxFit.cover);
    return Image.network(
      remoteUrl!,
      fit: BoxFit.cover,
      loadingBuilder:
          (_, child, progress) =>
              progress == null
                  ? child
                  : const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
      errorBuilder:
          (_, __, ___) => const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: AppColors.textSecondary,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerificationCubit>();
    final hasContent = _hasContent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: CustomText(
                text: title,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                textAlign: TextAlign.start,
              ),
            ),
            AnimatedOpacity(
              opacity: hasContent ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: readOnly ? null : () => _showSourceSheet(context, cubit),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: allowDocuments ? 96 : 145,
            decoration: BoxDecoration(
              color: hasContent ? Colors.white : const Color(0xFFFBFBFB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasContent ? AppColors.success : AppColors.border,
                width: hasContent ? 1.4 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child:
                    !hasContent
                        ? _EmptyContent(
                          key: const ValueKey('empty'),
                          isDocument: allowDocuments,
                          readOnly: readOnly,
                        )
                        : Stack(
                          key: ValueKey(_source),
                          fit: StackFit.expand,
                          children: [
                            _preview(),
                            if (!readOnly)
                              PositionedDirectional(
                                end: 10,
                                bottom: 10,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Only a locally picked file can be removed;
                                    // an uploaded one can only be replaced.
                                    if (file != null) ...[
                                      _Badge(
                                        icon: Icons.delete_outline,
                                        color: AppColors.error,
                                        onTap: () => cubit.removeFile(type),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    _Badge(
                                      icon: Icons.edit_outlined,
                                      color: AppColors.primary,
                                      onTap:
                                          () =>
                                              _showSourceSheet(context, cubit),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showSourceSheet(
    BuildContext context,
    VerificationCubit cubit,
  ) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SelectionBottomSheet(
          title: AppStrings.selectAlswrh,
          subtitle: AppStrings.chooseSourceAlswrhWhichWantAdd,
          children: [
            DialogOptionTile(
              icon: Icons.photo_library_outlined,
              title: AppStrings.gallery,
              subtitle: AppStrings.selectImagesFromAlbumAlswr,
              onTap: () {
                Navigator.pop(sheetContext);
                cubit.pickImage(type, ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
            DialogOptionTile(
              icon: Icons.photo_camera_outlined,
              title: AppStrings.camera,
              subtitle: AppStrings.captureImageNewBalkamyra,
              onTap: () async {
                Navigator.pop(sheetContext);
                final allowed = await PermissionGate.camera(
                  context,
                  message: AppStrings.cameraPermissionIdentityMessage,
                );
                if (!allowed) return;
                await cubit.pickImage(type, ImageSource.camera);
              },
            ),
            if (allowDocuments) ...[
              const SizedBox(height: 12),
              DialogOptionTile(
                icon: Icons.upload_file_outlined,
                title: AppStrings.pickFile,
                subtitle: AppStrings.pickFileSubtitle,
                onTap: () {
                  Navigator.pop(sheetContext);
                  cubit.pickDocument(type);
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyContent extends StatelessWidget {
  final bool isDocument;
  final bool readOnly;

  const _EmptyContent({
    super.key,
    required this.isDocument,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDocument
                  ? Icons.upload_file_outlined
                  : Icons.camera_alt_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(height: 8),
          CustomText(
            text:
                readOnly
                    ? AppStrings.noFileUploaded
                    : isDocument
                    ? '${AppStrings.uploadDocument} (${AppStrings.documentHint})'
                    : AppStrings.uploadDocument,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _PdfContent extends StatelessWidget {
  final String name;

  const _PdfContent({required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.picture_as_pdf_outlined,
              color: AppColors.error,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomText(
              text: name,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
              textAlign: TextAlign.start,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 80),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _Badge({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Colors.white,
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

// ═════════════════════════ Bottom bar ═════════════════════════

class _BottomBar extends StatelessWidget {
  final VerificationState state;

  const _BottomBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerificationCubit>();
    final showBack = state.currentStep > 0;
    // Edit mode has no plan step, so it does not wait for the plans.
    final plansReady =
        state.isEditMode ||
        (state.plansStatus == VerificationLoad.success &&
            state.plans.isNotEmpty);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child:
                showBack
                    ? Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: state.isSubmitting ? null : cubit.back,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                          ),
                          child: const CustomText(
                            text: AppStrings.previous,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          Expanded(
            child: CustomButton(
              title:
                  state.isSubmitting
                      ? true
                      : state.isLastStep
                      ? (state.isReadOnly
                          ? AppStrings.closeText
                          : state.isEditMode
                          ? AppStrings.hfzChanges
                          : AppStrings.submitAndPay)
                      : AppStrings.next,
              sizeTitle: 15,
              radius: 8,
              colorButton:
                  plansReady
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.4),
              onTap:
                  state.isSubmitting || !plansReady
                      ? null
                      : () async {
                        FocusScope.of(context).unfocus();
                        if (state.isReadOnly && state.isLastStep) {
                          Navigator.of(context).pop();
                          return;
                        }
                        final error = await cubit.next();
                        if (error != null) showMessage(error, value: false);
                      },
            ),
          ),
        ],
      ),
    );
  }
}
