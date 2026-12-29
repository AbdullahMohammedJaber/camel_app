// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/feature_plan_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/product/widget/feature_plan_bottom_sheet.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/seller/live/live_seller_cubit.dart';
import 'package:camel_market/managment/seller/live/live_seller_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/feature_plan_type.dart';
import 'package:camel_market/util/live_time_helper.dart';
import 'package:camel_market/util/storge/feature_plans_storage.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class LiveCreatePage extends StatelessWidget {
  const LiveCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LiveCreateView();
  }
}

class _LiveCreateView extends StatefulWidget {
  const _LiveCreateView();

  @override
  State<_LiveCreateView> createState() => _LiveCreateViewState();
}

class _LiveCreateViewState extends State<_LiveCreateView>
    with WidgetsBindingObserver {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;

    final cubit = context.read<SellerLiveCubit>();
    final liveState = cubit.state;
    if (!liveState.isPreviewReady &&
        liveState.status != SellerLiveStatus.preparing) {
      // Silent: only picks up a permission the user enabled in Settings.
      cubit.initPreview(interactive: false);
    }
  }

  Future<void> _startLiveWithPlan(
    BuildContext context,
    SellerLiveCubit cubit,
  ) async {
    final state = cubit.state;

    if (!state.isPreviewReady || cubit.engine == null) {
      showMessage(AppStrings.lmIsPrepareAlmaaynhYet, value: false);
      return;
    }

    if (state.title.trim().isEmpty) {
      showMessage(AppStrings.yrjaEnterTitleLiveStream, value: false);
      return;
    }

    if (state.description.trim().isEmpty) {
      showMessage(AppStrings.yrjaEnterWsfLiveStream, value: false);
      return;
    }

    final acceptedTerms = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _LiveTermsBottomSheet(),
    );

    if (acceptedTerms != true || !context.mounted) return;

    final plans =
        FeaturePlansStorage.read(
          featureType: FeaturePlanType.liveStream,
        ).where((plan) => plan.isActive && plan.id != null).toList();

    if (plans.isEmpty) {
      showMessage('لا توجد خطط متاحة لبدء البث', value: false);
      return;
    }

    final selectedPlan = await showModalBottomSheet<FeaturePlan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) =>
              FeaturePlanBottomSheet(plans: plans, costTitle: 'تكلفة بدء البث'),
    );

    if (selectedPlan == null || !context.mounted) return;
    await cubit.startLive(
      context,
      featurePlanId: selectedPlan.id!,
      duration: liveDurationFromPlan(selectedPlan),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SellerLiveCubit>();

    return BlocListener<SellerLiveCubit, SellerLiveState>(
      listenWhen: (previous, current) {
        return previous.errorMessage != current.errorMessage ||
            previous.successMessage != current.successMessage;
      },
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          showMessage(state.errorMessage!, value: false);
          cubit.clearMessages();
          return;
        }

        if (state.successMessage != null && state.successMessage!.isNotEmpty) {
          showMessage(state.successMessage!, value: true);

          cubit.clearMessages();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        appBar: AppBar(elevation: 0, toolbarHeight: 0),
        body: SafeArea(
          child: BlocBuilder<SellerLiveCubit, SellerLiveState>(
            builder: (context, state) {
              final isInitializing = state.status == SellerLiveStatus.preparing;
              final isStarting = state.status == SellerLiveStatus.starting;

              final page = Column(
                children: [
                  arrowLift(
                    context,
                    AppStrings.readyLlbthLive,
                    onBack: () => Navigator.maybePop(context),
                  ),
                  SizedBox(height: hi * 0.01),
                  const Divider(color: AppColors.border, thickness: 1),
                  SizedBox(height: hi * 0.02),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const _SectionTitle(title: AppStrings.previewCamera),
                          const SizedBox(height: 14),
                          _CameraPreviewCard(
                            engine: cubit.engine,
                            isCameraOn: state.isCameraOn,
                            isMicOn: state.isMicOn,
                            isPreviewReady: state.isPreviewReady,
                            isInitializing: isInitializing,
                            needsPermission:
                                state.status ==
                                SellerLiveStatus.permissionDenied,
                            onEnableTap: cubit.initPreview,
                            onCameraTap: cubit.toggleCamera,
                            onMicTap: cubit.toggleMic,
                          ),
                          SizedBox(height: hi * 0.04),
                          const _SectionTitle(
                            title: AppStrings.titleLiveStream,
                          ),
                          SizedBox(height: hi * 0.01),
                          _CustomTextField(
                            controller: _titleController,
                            hintText: AppStrings.enterTitleLiveStream,
                            onChanged: cubit.onTitleChanged,
                          ),
                          SizedBox(height: hi * 0.01),
                          const _SectionTitle(title: AppStrings.description),
                          SizedBox(height: hi * 0.01),
                          _CustomTextField(
                            controller: _descriptionController,
                            hintText: AppStrings.aktbWsfLlbth,
                            maxLines: 5,
                            onChanged: cubit.onDescriptionChanged,
                          ),
                          const SizedBox(height: 26),
                          const _TipsCard(),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    color: const Color(0xFFF8F8F8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 108,
                          height: 56,
                          child: OutlinedButton(
                            onPressed:
                                isStarting
                                    ? null
                                    : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFD9D9D9)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: CustomText(
                              text: AppStrings.cancel,
                              color: AppColors.secondary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed:
                                  isStarting
                                      ? null
                                      : () =>
                                          _startLiveWithPlan(context, cubit),
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFFB89C74),
                                disabledBackgroundColor: const Color(
                                  0xFFB89C74,
                                ).withOpacity(0.6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child:
                                  isStarting
                                      ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                      : CustomText(
                                        text: AppStrings.startLiveStreamLive,
                                        color: Colors.white,
                                        fontSize: 18,

                                        fontWeight: FontWeight.w800,
                                      ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              // Leaving now would pay for a live that never goes on air.
              return PopScope(canPop: !isStarting, child: page);
            },
          ),
        ),
      ),
    );
  }
}

class _LiveTermsBottomSheet extends StatefulWidget {
  const _LiveTermsBottomSheet();

  @override
  State<_LiveTermsBottomSheet> createState() => _LiveTermsBottomSheetState();
}

class _LiveTermsBottomSheetState extends State<_LiveTermsBottomSheet> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CustomText(
                text: AppStrings.alshrwtWalahkam,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFF222222),
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              const CustomText(
                text: 'الشروط :',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFF333333),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              const _LiveTermText(
                text:
                    '1-هذا البث المباشر يقدم لأغراض ترفيهية أو تجريبية فقط، وقد لا يعكس دائماً واقعية أو مباشرة في الوقت الحقيقي.',
              ),
              const _LiveTermText(
                text: '2-هذا البث المباشر يقدم لأغراض ترفيهية أو تجريبية فقط',
              ),
              const _LiveTermText(
                text: '3-هذا البث المباشر يقدم لأغراض ترفيهية أو تجريبية فقط',
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Checkbox(
                      value: _accepted,
                      activeColor: const Color(0xFFB89C74),
                      side: const BorderSide(
                        color: Color(0xFFCFCFCF),
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _accepted = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: CustomText(
                      text: 'لقد قرأت وأوافق على الشروط و الأحكام',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Color(0xFF333333),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      _accepted ? () => Navigator.of(context).pop(true) : null,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFFB89C74),
                    disabledBackgroundColor: const Color(
                      0xFFB89C74,
                    ).withOpacity(0.45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const CustomText(
                    text: AppStrings.continueText,
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveTermText extends StatelessWidget {
  final String text;

  const _LiveTermText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: CustomText(
        text: text,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: Color(0xFF4A4A4A),
          fontSize: 14,
          height: 1.45,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: CustomText(
        text: title,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _CameraPreviewCard extends StatelessWidget {
  final RtcEngine? engine;
  final bool isCameraOn;
  final bool isMicOn;
  final bool isPreviewReady;
  final bool isInitializing;
  final bool needsPermission;
  final Future<void> Function() onEnableTap;
  final Future<void> Function() onCameraTap;
  final Future<void> Function() onMicTap;

  const _CameraPreviewCard({
    required this.engine,
    required this.isCameraOn,
    required this.isMicOn,
    required this.isPreviewReady,
    required this.isInitializing,
    required this.needsPermission,
    required this.onEnableTap,
    required this.onCameraTap,
    required this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox.expand(child: _buildPreviewContent()),
          ),
          Positioned(
            bottom: 26,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CircleControlButton(
                  icon:
                      isCameraOn
                          ? Icons.videocam_outlined
                          : Icons.videocam_off_outlined,
                  backgroundColor: Colors.white.withOpacity(0.92),
                  iconColor: const Color(0xFF24415C),
                  onTap: onCameraTap,
                ),
                const SizedBox(width: 22),
                _CircleControlButton(
                  icon:
                      isMicOn ? Icons.mic_none_rounded : Icons.mic_off_rounded,
                  backgroundColor: const Color(0xFFF7F3E7),
                  iconColor: const Color(0xFFC6A326),
                  onTap: onMicTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (needsPermission) {
      return Container(
        color: const Color(0xFFD9D9D9),
        alignment: Alignment.center,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CustomText(
              text: AppStrings.livePermissionNeeded,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onEnableTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB89C74),
              ),
              child: const CustomText(
                text: AppStrings.enableCameraAndMic,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (!isPreviewReady || engine == null) {
      return Container(
        color: const Color(0xFFD9D9D9),
        alignment: Alignment.center,
        child: const CustomText(
          text: AppStrings.loadingPrepareAlmaaynh,
          style: TextStyle(
            color: Colors.black54,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    if (!isCameraOn) {
      return Container(
        color: const Color(0xFF202020),
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off_rounded, color: Colors.white70, size: 52),
            SizedBox(height: 10),
            CustomText(
              text: AppStrings.cameraStopped,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: engine!,
        canvas: const VideoCanvas(uid: 0),
        useAndroidSurfaceView: Platform.isAndroid,
      ),
    );
  }
}

class _CircleControlButton extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Future<void> Function() onTap;

  const _CircleControlButton({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 76,
          height: 76,
          child: Icon(icon, color: iconColor, size: 34),
        ),
      ),
    );
  }
}

class _CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _CustomTextField({
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 16, color: Color(0xFF202020)),
      decoration: InputDecoration(
        hintText: hintText,
        hintTextDirection: TextDirection.rtl,
        hintStyle: const TextStyle(color: Color(0xFFB7B7B7), fontSize: 16),
        filled: true,
        fillColor: const Color(0xFFF8F8F8),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18,
          vertical: maxLines == 1 ? 18 : 20,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFE3E3E3), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFB89C74), width: 1.4),
        ),
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE3E3E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          CustomText(
            text: AppStrings.tipsLlbthLive,
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 14),
          _TipText(text: AppStrings.makeSureFromAtsalInternetStrongWmstqr),
          SizedBox(height: 10),
          _TipText(text: AppStrings.chooseMkanALightingGood),
          SizedBox(height: 10),
          _TipText(text: AppStrings.speakClearlyVoiceAudible),
          SizedBox(height: 10),
          _TipText(text: AppStrings.showProductsClearlyViewers),
        ],
      ),
    );
  }
}

class _TipText extends StatelessWidget {
  final String text;

  const _TipText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.rtl,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: CustomText(
            text: '•',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF3E3E3E),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: CustomText(
            text: text,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Color(0xFF3E3E3E),
              fontSize: 14,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
