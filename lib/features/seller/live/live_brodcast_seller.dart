// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/live/live_commint_model.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/managment/shared/live/live_comments_signalr_service.dart';
import 'package:camel_market/managment/shared/live/live_comments_cubit.dart';
import 'package:camel_market/managment/shared/live/live_comments_state.dart';

import 'package:camel_market/managment/seller/live/live_seller_cubit.dart';
import 'package:camel_market/managment/seller/live/live_seller_state.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';

class SellerLiveBroadcastPage extends StatelessWidget {
  const SellerLiveBroadcastPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sellerState = context.read<SellerLiveCubit>().state;

    final liveStreamId =
        int.tryParse(sellerState.liveId.toString()) ??
        int.tryParse(sellerState.id.toString()) ??
        0;
    final channelName = sellerState.channelName ?? 'test1';

    return BlocProvider(
      create:
          (_) => LiveCommentsCubit(LiveCommentsService())..connect(
            baseUrl: ApiService.url,
            channelName: channelName,
            liveStreamId: liveStreamId,
          ),
      child: const _SellerLiveBroadcastView(),
    );
  }
}

class _SellerLiveBroadcastView extends StatefulWidget {
  const _SellerLiveBroadcastView();

  @override
  State<_SellerLiveBroadcastView> createState() =>
      _SellerLiveBroadcastViewState();
}

class _SellerLiveBroadcastViewState extends State<_SellerLiveBroadcastView> {
  bool _isHandlingReportedStop = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SellerLiveCubit, SellerLiveState>(
          listenWhen:
              (previous, current) =>
                  previous.errorMessage != current.errorMessage &&
                  current.errorMessage != null &&
                  current.errorMessage!.isNotEmpty,
          listener: (context, state) {
            showMessage(state.errorMessage!, value: false);
            context.read<SellerLiveCubit>().clearMessages();
          },
        ),
        // Same connection as the comments: a second one in the group would be
        // counted as a viewer.
        BlocListener<LiveCommentsCubit, LiveCommentsState>(
          listenWhen:
              (previous, current) =>
                  !previous.isLiveEnded && current.isLiveEnded,
          listener:
              (context, state) =>
                  _handleReportedStop(context, state.liveEndedPayload),
        ),
        BlocListener<LiveCommentsCubit, LiveCommentsState>(
          listenWhen:
              (previous, current) =>
                  previous.errorMessage != current.errorMessage &&
                  current.errorMessage != null &&
                  current.errorMessage!.isNotEmpty,
          listener: (context, state) {
            showMessage(state.errorMessage!, value: false);
            context.read<LiveCommentsCubit>().clearError();
          },
        ),
      ],
      child: BlocBuilder<SellerLiveCubit, SellerLiveState>(
        builder: (context, sellerState) {
          final cubit = context.read<SellerLiveCubit>();

          final page = Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _LocalBroadcastView(
                      engine: sellerState.isFinishing ? null : cubit.engine,
                      isCameraOn: sellerState.isCameraOn,
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _LiveBadge(
                              viewerCount: context
                                  .select<LiveCommentsCubit, int>(
                                    (cubit) => cubit.state.audienceCount,
                                  ),
                            ),
                            if (sellerState.endsAt != null) ...[
                              const SizedBox(height: 8),
                              _LiveRemainingTime(endsAt: sellerState.endsAt!),
                            ],
                            if (sellerState.isReconnecting) ...[
                              const SizedBox(height: 8),
                              const _ReconnectingBadge(),
                            ],
                          ],
                        ),
                        const Spacer(),
                        _RightControls(cubit: cubit, state: sellerState),
                      ],
                    ),
                  ),
                  const Positioned(
                    left: 12,
                    right: 12,
                    bottom: 78,
                    child: _CommentsOverlay(),
                  ),
                  const Positioned(
                    bottom: 10,
                    left: 5,
                    right: 5,
                    child: LiveCommentInput(),
                  ),
                ],
              ),
            ),
          );

          // Back must not leave the live open on the server with no seller.
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop || sellerState.isFinishing) return;
              _confirmEndLive(context, cubit);
            },
            child: page,
          );
        },
      ),
    );
  }

  Future<void> _handleReportedStop(
    BuildContext context,
    Object? payload,
  ) async {
    if (_isHandlingReportedStop) return;
    _isHandlingReportedStop = true;

    final message = _readLiveEndedMessage(payload);
    // False when the seller (or the timer) is ending the live: the server's
    // "live ended" is then only the answer to that, not a stop by reports.
    final stopped = await context.read<SellerLiveCubit>().stopBroadcast();
    if (!stopped || !context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => _ReportedStopBottomSheet(
            message: message,
            onReturn: () => Navigator.of(sheetContext).pop(),
          ),
    );

    toRemoveAll(RootSellerScreen());
  }

  String _readLiveEndedMessage(Object? payload) {
    if (payload is Map<String, dynamic>) {
      return payload['message']?.toString().trim().isNotEmpty == true
          ? payload['message'].toString()
          : 'تم إيقاف البث بسبب وصول البلاغات إلى الحد المسموح';
    }

    if (payload is Map) {
      final data = Map<String, dynamic>.from(payload);
      return data['message']?.toString().trim().isNotEmpty == true
          ? data['message'].toString()
          : 'تم إيقاف البث بسبب وصول البلاغات إلى الحد المسموح';
    }

    final text = payload?.toString().trim();
    if (text != null && text.isNotEmpty) return text;

    return 'تم إيقاف البث بسبب وصول البلاغات إلى الحد المسموح';
  }
}

class _LiveBadge extends StatelessWidget {
  final int viewerCount;

  const _LiveBadge({required this.viewerCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            AppStrings.live,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.45),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.visibility_outlined,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                viewerCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Time left before the live stops on its own.
class _LiveRemainingTime extends StatefulWidget {
  final DateTime endsAt;

  const _LiveRemainingTime({required this.endsAt});

  @override
  State<_LiveRemainingTime> createState() => _LiveRemainingTimeState();
}

class _LiveRemainingTimeState extends State<_LiveRemainingTime> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var left = widget.endsAt.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;

    String two(int n) => n.toString().padLeft(2, '0');
    final text =
        '${two(left.inHours)}:${two(left.inMinutes.remainder(60))}:${two(left.inSeconds.remainder(60))}';
    final isLastMinute = left.inSeconds <= 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color:
            isLastMinute
                ? Colors.red.withOpacity(0.85)
                : Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportedStopBottomSheet extends StatefulWidget {
  final String message;
  final VoidCallback onReturn;

  const _ReportedStopBottomSheet({
    required this.message,
    required this.onReturn,
  });

  @override
  State<_ReportedStopBottomSheet> createState() =>
      _ReportedStopBottomSheetState();
}

class _ReportedStopBottomSheetState extends State<_ReportedStopBottomSheet> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 5), widget.onReturn);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 34),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFFDDB82F),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.block_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'تم إيقاف البث',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF242424),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF333333),
                  fontSize: 17,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'وتم تقييد البث المباشر لمدة ',
                      style: TextStyle(color: Color(0xFF333333)),
                    ),
                    TextSpan(
                      text: '24 ساعة',
                      style: TextStyle(color: Color(0xFFDDB82F)),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: widget.onReturn,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFFDDB82F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'عودة',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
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

class _RightControls extends StatelessWidget {
  final SellerLiveCubit cubit;
  final SellerLiveState state;

  const _RightControls({required this.cubit, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleBtn(
          icon: Icons.close,
          onTap: () => _confirmEndLive(context, cubit),
        ),
        const SizedBox(height: 12),
        _CircleBtn(
          icon:
              state.isCameraOn
                  ? Icons.videocam_outlined
                  : Icons.videocam_off_outlined,
          onTap: cubit.toggleCamera,
        ),
        const SizedBox(height: 12),
        _CircleBtn(
          icon: state.isMicOn ? Icons.mic_none_rounded : Icons.mic_off_rounded,
          onTap: cubit.toggleMic,
        ),
        const SizedBox(height: 12),
        _CircleBtn(
          icon: Icons.cameraswitch_outlined,
          onTap: cubit.switchCamera,
        ),
      ],
    );
  }
}

Future<void> _confirmEndLive(
  BuildContext context,
  SellerLiveCubit cubit,
) async {
  final shouldLeave = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppStrings.cancel,
    barrierColor: Colors.black.withOpacity(0.62),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const _EndLiveConfirmationDialog();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );

      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1).animate(curvedAnimation),
          child: child,
        ),
      );
    },
  );

  if (shouldLeave == true) {
    await cubit.endLive();
  }
}

class _ReconnectingBadge extends StatelessWidget {
  const _ReconnectingBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        AppStrings.liveReconnecting,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EndLiveConfirmationDialog extends StatelessWidget {
  const _EndLiveConfirmationDialog();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: MediaQuery.sizeOf(context).width * 0.86,
            constraints: const BoxConstraints(maxWidth: 360),
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.22),
                  blurRadius: 28,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEFEF),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.power_settings_new_rounded,
                    color: Color(0xFFE53935),
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'إنهاء البث',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF222222),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'هل تود إنهاء البث والمغادرة؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF555555),
                    fontSize: 15,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF333333),
                            side: const BorderSide(color: Color(0xFFE0E0E0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            AppStrings.cancel,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(0xFFE53935),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'مغادرة',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CommentsOverlay extends StatelessWidget {
  const _CommentsOverlay();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: BlocBuilder<LiveCommentsCubit, LiveCommentsState>(
        builder: (context, state) {
          final comments = state.comments;

          if (comments.isEmpty) {
            return const SizedBox.shrink();
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: ShaderMask(
              shaderCallback: (Rect rect) {
                return const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0.0, 0.72, 1.0],
                ).createShader(rect);
              },
              blendMode: BlendMode.dstIn,
              child: ListView.builder(
                reverse: true,
                padding: EdgeInsets.zero,
                itemCount: comments.length,
                itemBuilder: (context, index) {
                  final reversedIndex = comments.length - 1 - index;
                  final comment = comments[reversedIndex];

                  return TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 280),
                    tween: Tween(begin: 0.85, end: 1.0),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 10 * (1 - value)),
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _CommentBubble(comment: comment),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CommentBubble extends StatelessWidget {
  final LiveCommentModel comment;

  const _CommentBubble({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.38),
          borderRadius: BorderRadius.circular(18),
        ),
        child: RichText(
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            children: [
              TextSpan(
                text: '${comment.userName}: ',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              TextSpan(
                text: comment.message,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LiveCommentInput extends StatefulWidget {
  const LiveCommentInput({super.key});

  @override
  State<LiveCommentInput> createState() => _LiveCommentInputState();
}

class _LiveCommentInputState extends State<LiveCommentInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    FocusScope.of(context).unfocus();
    await context.read<LiveCommentsCubit>().sendComment();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LiveCommentsCubit, LiveCommentsState>(
      listenWhen:
          (previous, current) =>
              previous.currentMessage != current.currentMessage,
      listener: (context, state) {
        if (_controller.text != state.currentMessage) {
          _controller.value = TextEditingValue(
            text: state.currentMessage,
            selection: TextSelection.collapsed(
              offset: state.currentMessage.length,
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.black.withOpacity(0.4)),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white),
                onChanged: context.read<LiveCommentsCubit>().onMessageChanged,
                onSubmitted: (_) => _submitComment(),
                decoration: InputDecoration(
                  hintText: AppStrings.addComment,
                  hintStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: _submitComment,
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.share, color: Colors.white, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalBroadcastView extends StatelessWidget {
  final RtcEngine? engine;
  final bool isCameraOn;

  const _LocalBroadcastView({required this.engine, required this.isCameraOn});

  @override
  Widget build(BuildContext context) {
    if (engine == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!isCameraOn) {
      return Container(
        color: const Color(0xFF111111),
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off, color: Colors.white70, size: 60),
            SizedBox(height: 12),
            Text(
              AppStrings.cameraClosed,
              style: TextStyle(color: Colors.white70, fontSize: 16),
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

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Future<void> Function() onTap;

  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.45),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 58,
          height: 58,
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
