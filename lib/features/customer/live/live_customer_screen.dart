// ignore_for_file: deprecated_member_use

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:camel_market/core/data/response/live/live_commint_model.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/managment/shared/live/live_comments_signalr_service.dart';
import 'package:camel_market/managment/shared/live/live_comments_cubit.dart';
import 'package:camel_market/managment/shared/live/live_comments_state.dart';
import 'package:camel_market/managment/customer/live/live_customer_cubit.dart';
import 'package:camel_market/managment/customer/live/live_customer_state.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/guest_guard.dart';

class LiveCustomerScreen extends StatelessWidget {
  final String id;
  final String channelName;

  const LiveCustomerScreen({
    super.key,
    required this.id,
    required this.channelName,
  });

  @override
  Widget build(BuildContext context) {
    final int? liveStreamId = int.tryParse(id);

    if (liveStreamId == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            AppStrings.numberLiveStreamNotValid,
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (_) =>
                  LiveCustomerCubit()
                    ..initAndJoinAsAudience(id: id, channelName: channelName),
        ),
        BlocProvider(
          create:
              (_) => LiveCommentsCubit(LiveCommentsService())..connect(
                baseUrl: ApiService.url,
                channelName: channelName,
                liveStreamId: liveStreamId,
              ),
        ),
      ],
      child: _LiveCustomerView(liveStreamId: liveStreamId),
    );
  }
}

class _LiveCustomerView extends StatefulWidget {
  final int liveStreamId;

  const _LiveCustomerView({required this.liveStreamId});

  @override
  State<_LiveCustomerView> createState() => _LiveCustomerViewState();
}

class _LiveCustomerViewState extends State<_LiveCustomerView> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LiveCommentsCubit, LiveCommentsState>(
          listenWhen:
              (previous, current) =>
                  !previous.isLiveEnded && current.isLiveEnded,
          listener:
              (context, state) =>
                  context.read<LiveCustomerCubit>().finishLive(),
        ),
        BlocListener<LiveCustomerCubit, LiveCustomerState>(
          listenWhen:
              (previous, current) =>
                  previous.status != CustomerLiveStatus.liveEnded &&
                  current.status == CustomerLiveStatus.liveEnded,
          listener: (context, state) {
            _closeAfterHostEnded(context);
          },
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
      child: BlocBuilder<LiveCustomerCubit, LiveCustomerState>(
        builder: (context, state) {
          final cubit = context.read<LiveCustomerCubit>();

          // Leaving the page closes the cubit, which leaves the channel.
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(child: _buildBody(state, cubit)),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: _TopBar(
                      liveStreamId: widget.liveStreamId,
                      isSoundOn: state.isSoundOn,
                      onSoundTap: cubit.toggleSound,
                      onBack: () => Navigator.pop(context),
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
        },
      ),
    );
  }

  void _closeAfterHostEnded(BuildContext context) {
    showMessage(AppStrings.endedLiveStreamLive, value: true);
    // With a dialog or page open above the live, popping would close that one
    // instead. The "live ended" view is waiting underneath.
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
  }

  Widget _buildBody(LiveCustomerState state, LiveCustomerCubit cubit) {
    if (state.status == CustomerLiveStatus.loading ||
        state.status == CustomerLiveStatus.engineInitializing ||
        state.status == CustomerLiveStatus.tokenLoading ||
        state.status == CustomerLiveStatus.joining) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == CustomerLiveStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 50),
              const SizedBox(height: 16),
              Text(
                state.errorMessage ?? AppStrings.happenedError,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed:
                    () => cubit.initAndJoinAsAudience(
                      id: state.id!,
                      channelName: state.channelName!,
                    ),
                child: const Text(AppStrings.retryTryAgain),
              ),
            ],
          ),
        ),
      );
    }

    if (state.isLiveEnded || state.status == CustomerLiveStatus.liveEnded) {
      return const Center(child: _LiveEndedView());
    }

    if (state.remoteUid != null && cubit.engine != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: cubit.engine!,
              canvas: VideoCanvas(uid: state.remoteUid),
              connection: RtcConnection(channelId: state.channelName),
            ),
          ),
          // Covers the last frame, which stays frozen on the video view.
          if (state.isReconnecting)
            const _LiveNotice(text: AppStrings.liveReconnecting, isBusy: true)
          else if (!state.isHostVideoOn)
            const _LiveNotice(
              text: AppStrings.liveHostVideoOff,
              icon: Icons.videocam_off_outlined,
            ),
        ],
      );
    }

    if (state.isReconnecting) {
      return const _LiveNotice(text: AppStrings.liveReconnecting, isBusy: true);
    }

    return _LiveNotice(
      text:
          state.isHostAway
              ? AppStrings.liveHostAway
              : AppStrings.waitingStartVideoSeller,
      isBusy: state.isHostAway,
    );
  }
}

/// A message in place of the video.
class _LiveNotice extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool isBusy;

  const _LiveNotice({required this.text, this.icon, this.isBusy = false});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isBusy) const CircularProgressIndicator(color: Colors.white),
            if (icon != null) Icon(icon, color: Colors.white70, size: 52),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final int liveStreamId;
  final bool isSoundOn;
  final VoidCallback onSoundTap;
  final VoidCallback onBack;

  const _TopBar({
    required this.liveStreamId,
    required this.isSoundOn,
    required this.onSoundTap,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onBack,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            AppStrings.live,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        const _ViewerCount(),
        const Spacer(),
        InkWell(
          onTap: onSoundTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSoundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: () => showLiveReportDialog(context, liveStreamId),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.flag_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewerCount extends StatelessWidget {
  const _ViewerCount();

  @override
  Widget build(BuildContext context) {
    final count = context.select<LiveCommentsCubit, int>(
      (cubit) => cubit.state.audienceCount,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.visibility_outlined, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            // This viewer always counts, even before the server answers.
            '${count < 1 ? 1 : count}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showLiveReportDialog(
  BuildContext context,
  int liveStreamId,
) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _LiveReportDialog(liveStreamId: liveStreamId),
  );
}

class _LiveReportDialog extends StatefulWidget {
  final int liveStreamId;

  const _LiveReportDialog({required this.liveStreamId});

  @override
  State<_LiveReportDialog> createState() => _LiveReportDialogState();
}

class _LiveReportDialogState extends State<_LiveReportDialog> {
  final TextEditingController _notesController = TextEditingController();
  _LiveReportReason _selectedReason = _LiveReportReason.inappropriateContent;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    final result = await DioClient().request<Map<String, dynamic>>(
      path: ApiService.reportLive,
      method: 'POST',
      data: {
        'liveStream_Id': widget.liveStreamId,
        'reason': _selectedReason.value,
        'notes': _notesController.text.trim(),
      },
    );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });

    final responseSucceeded = result.data?['success'] != false;

    if (result.isSuccess && responseSucceeded) {
      Navigator.of(context).pop();
      showMessage(
        result.messageAsString.isNotEmpty
            ? result.messageAsString
            : 'تم إرسال البلاغ بنجاح',
        value: true,
      );
      return;
    }

    showMessage(
      result.messageAsString.isNotEmpty
          ? result.messageAsString
          : AppStrings.error_try,
      value: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('الإبلاغ عن البث'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<_LiveReportReason>(
                value: _selectedReason,
                decoration: const InputDecoration(
                  labelText: 'سبب البلاغ',
                  border: OutlineInputBorder(),
                ),
                items:
                    _LiveReportReason.values.map((reason) {
                      return DropdownMenuItem<_LiveReportReason>(
                        value: reason,
                        child: Text(reason.label),
                      );
                    }).toList(),
                onChanged:
                    _isSubmitting
                        ? null
                        : (value) {
                          if (value == null) return;
                          setState(() {
                            _selectedReason = value;
                          });
                        },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _notesController,
                enabled: !_isSubmitting,
                minLines: 3,
                maxLines: 5,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'الوصف أو الملاحظات',
                  hintText: 'اكتب تفاصيل البلاغ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitReport,
            child:
                _isSubmitting
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Text('إرسال البلاغ'),
          ),
        ],
      ),
    );
  }
}

enum _LiveReportReason {
  inappropriateContent(1, 'محتوى غير لائق'),
  violence(2, 'عنف'),
  harassment(3, 'إساءة أو تنمر'),
  fraud(4, 'احتيال'),
  spam(5, 'سبام'),
  copyright(6, 'انتهاك حقوق الملكية'),
  animalAbuse(7, 'إساءة للحيوانات'),
  other(8, 'أخرى');

  final int value;
  final String label;

  const _LiveReportReason(this.value, this.label);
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
    if (_controller.text.trim().isEmpty) return;

    // Commenting needs a verified account (guests get the login prompt).
    if (!await requireVerifiedAccount(context)) return;
    if (!mounted) return;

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

class _LiveEndedView extends StatelessWidget {
  const _LiveEndedView();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.videocam_off, color: Colors.white, size: 48),
          SizedBox(height: 12),
          Text(
            AppStrings.endedLiveStreamLive,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
