// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/managment/conversation/chat_cubit.dart';
import 'package:camel_market/managment/conversation/chat_state.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/constants/app_strings.dart';

enum ChatEntryType { fromProduct, fromConversationList }

class ChatScreen extends StatefulWidget {
  final ChatEntryType entryType;
  final String? sellerId;
  final int? conversationId;
  final String sellerName;
  final String? sellerPhone;

  const ChatScreen({
    super.key,
    required this.entryType,
    required this.sellerName,
    this.sellerId,
    this.conversationId,
    this.sellerPhone,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const String _receiveEventName = 'ReceiveMessage';

  bool get _isCustomer => HelperAuth().getUser()?.data?.role == 'Customer';

  @override
  void initState() {
    super.initState();

    final chatCubit = context.read<ChatCubit>();

    Future.microtask(() async {
      if (widget.entryType == ChatEntryType.fromProduct) {
        if (widget.sellerId == null) return;

        await chatCubit.initChat(
          sellerId: widget.sellerId!,
          hubBaseUrl: ApiService.url,
          receiveEventName: _receiveEventName,
        );
      } else {
        if (widget.conversationId == null) return;

        await chatCubit.openExistingConversation(
          conversationId: widget.conversationId!,
          hubBaseUrl: ApiService.url,
          receiveEventName: _receiveEventName,
        );
      }

      _scrollToBottom(animated: false);
    });
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      final position = _scrollController.position.maxScrollExtent;

      if (animated) {
        _scrollController.animateTo(
          position,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(position);
      }
    });
  }

  Future<void> _sendMessage() async {
    await context.read<ChatCubit>().sendMessage();
  }

  @override
  void dispose() {
    context.read<ChatCubit>().resetActiveChat();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatCubit, ChatState>(
          listenWhen:
              (p, c) =>
                  p.error != c.error && c.error != null && c.error!.isNotEmpty,
          listener: (context, state) {
            showMessage(state.error!, value: false);
            context.read<ChatCubit>().clearError();
          },
        ),
        BlocListener<ChatCubit, ChatState>(
          listenWhen:
              (p, c) =>
                  p.messages.length != c.messages.length ||
                  p.currentMessage != c.currentMessage ||
                  p.messagesStatus != c.messagesStatus,
          listener: (context, state) {
            final firstLoadDone =
                state.messagesStatus == RequestStatus.success &&
                state.messages.isNotEmpty;

            if (firstLoadDone) {
              _scrollToBottom(animated: false);
            } else {
              _scrollToBottom();
            }

            if (_controller.text != state.currentMessage) {
              _controller.value = TextEditingValue(
                text: state.currentMessage,
                selection: TextSelection.collapsed(
                  offset: state.currentMessage.length,
                ),
              );
            }
          },
        ),
        BlocListener<ChatCubit, ChatState>(
          listenWhen:
              (previous, current) =>
                  previous.messageLimitExceededSignal !=
                      current.messageLimitExceededSignal &&
                  current.messageLimitExceededSignal > 0,
          listener: (context, state) {
            _showMessageLimitSheet(context);
          },
        ),
      ],
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFF0F4F3),
        body: SafeArea(
          child: Column(
            children: [
              _ChatAppBar(sellerName: widget.sellerName),
              if (_isCustomer) const _CustomerMessageLimitNotice(),
              Expanded(
                child: BlocBuilder<ChatCubit, ChatState>(
                  builder: (context, state) {
                    final isMessagesLoading =
                        state.messagesStatus == RequestStatus.loading;

                    final isHubConnecting =
                        state.messagesStatus == RequestStatus.success &&
                        state.hubStatus == HubConnectionStatus.connecting;

                    final isHubFailed =
                        state.messagesStatus == RequestStatus.success &&
                        state.hubStatus == HubConnectionStatus.failure;

                    if (isMessagesLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (isHubConnecting) {
                      return Column(
                        children: [
                          if (state.messages.isNotEmpty)
                            Expanded(
                              child: _MessagesList(
                                scrollController: _scrollController,
                                messages: state.messages,
                              ),
                            )
                          else
                            const Expanded(
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: const Text(
                              AppStrings.loadingConnectionChatLive,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    if (isHubFailed) {
                      return Column(
                        children: [
                          Expanded(
                            child:
                                state.messages.isEmpty
                                    ? const Center(
                                      child: Text(
                                        AppStrings
                                            .doneLoadingMessagesButFailedConnectionChatLive,
                                      ),
                                    )
                                    : _MessagesList(
                                      scrollController: _scrollController,
                                      messages: state.messages,
                                    ),
                          ),
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  AppStrings.failedConnectionChatLive,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 42,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      context.read<ChatCubit>().retryConnectHub(
                                        receiveEventName: _receiveEventName,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      AppStrings.retryTryAgain,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }

                    if (state.messages.isEmpty) {
                      return const EmptyState(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: AppStrings.noNoMessagesYet,
                      );
                    }

                    return _MessagesList(
                      scrollController: _scrollController,
                      messages: state.messages,
                    );
                  },
                ),
              ),
              BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  return _InputBar(
                    controller: _controller,
                    onChanged: context.read<ChatCubit>().onMessageChanged,
                    onSend: _sendMessage,
                    enabled: state.canSend,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showMessageLimitSheet(BuildContext context) async {
    FocusScope.of(context).unfocus();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MessageLimitBottomSheet(sellerPhone: widget.sellerPhone),
    );
  }
}

class _CustomerMessageLimitNotice extends StatelessWidget {
  const _CustomerMessageLimitNotice();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE7C85A).withValues(alpha: 0.55),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFDDB82F),
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'لديك 15 رسالة فقط في هذه المحادثة.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFF333333),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageLimitBottomSheet extends StatelessWidget {
  final String? sellerPhone;

  const _MessageLimitBottomSheet({required this.sellerPhone});

  @override
  Widget build(BuildContext context) {
    final phone = _formatSellerPhone(sellerPhone);
    final hasPhone = phone != null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(28, 14, 28, 28),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4E4E4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDB82F),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFDDB82F).withValues(alpha: 0.28),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mail_outline_rounded,
                    color: Colors.white,
                    size: 46,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'لقد تجاوزت الحد المسموح',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF242424),
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'لقد تجاوزت الحد اليومي المسموح للرسائل\n',
                      ),
                      TextSpan(text: 'وهو '),
                      TextSpan(
                        text: '15 رسالة',
                        style: TextStyle(
                          color: Color(0xFFDDB82F),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(text: ' يمكنك التواصل مع البائع\n'),
                      TextSpan(text: 'من خلال الرقم التالي'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF333333),
                    fontSize: 17,
                    height: 1.7,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                _SellerPhoneCard(phone: phone, hasPhone: hasPhone),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: const Color(0xFFDDB82F),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'عودة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _formatSellerPhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }
}

class _SellerPhoneCard extends StatelessWidget {
  final String? phone;
  final bool hasPhone;

  const _SellerPhoneCard({required this.phone, required this.hasPhone});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E6E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFFAF2DA),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasPhone
                  ? Icons.phone_in_talk_outlined
                  : Icons.phone_disabled_outlined,
              color: const Color(0xFFDDB82F),
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'رقم الجوال',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Color(0xFF8A8A8A),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  // The backend hides the number from other countries.
                  hasPhone ? phone! : AppStrings.contactNumberSameCountryOnly,
                  textAlign: TextAlign.right,
                  textDirection:
                      hasPhone ? TextDirection.ltr : TextDirection.rtl,
                  style: TextStyle(
                    color:
                        hasPhone
                            ? const Color(0xFF111111)
                            : const Color(0xFF777777),
                    fontSize: hasPhone ? 15 : 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesList extends StatelessWidget {
  final ScrollController scrollController;
  final List<ChatUiMessage> messages;

  const _MessagesList({required this.scrollController, required this.messages});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        return _MessageBubble(message: msg);
      },
    );
  }
}

class _ChatAppBar extends StatelessWidget {
  final String sellerName;

  const _ChatAppBar({required this.sellerName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        bottom: 12,
        right: 16,
        left: 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: SizedBox(
              height: 40,
              width: 40,
              child: Center(child: SvgPicture.asset(AppAssets.arrowLeft)),
            ),
          ),
          const SizedBox(width: 5),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primary],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              sellerName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatUiMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();
    final bool isMine = message.isMine;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment:
                isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
            textDirection: TextDirection.ltr,
            children: [
              GestureDetector(
                onTap:
                    message.deliveryStatus == ChatMessageDeliveryStatus.failed
                        ? () => context.read<ChatCubit>().retryMessage(
                          message.localId,
                        )
                        : null,
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: 78,
                    maxWidth: MediaQuery.of(context).size.width * 0.68,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isMine
                            ? _bubbleColor(message.deliveryStatus)
                            : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft:
                          isMine
                              ? const Radius.circular(18)
                              : const Radius.circular(6),
                      bottomRight:
                          isMine
                              ? const Radius.circular(6)
                              : const Radius.circular(18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            isMine
                                ? AppColors.primary.withOpacity(0.20)
                                : Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    message.text,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.5,
                      color: isMine ? Colors.white : const Color(0xFF1A1A2E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment:
                isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
            textDirection: TextDirection.ltr,
            children: [
              _MessageMetaInline(
                isMine: isMine,
                timeText: cubit.formatMessageTime(message.createdAt),
                deliveryStatus: message.deliveryStatus,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _bubbleColor(ChatMessageDeliveryStatus status) {
    switch (status) {
      case ChatMessageDeliveryStatus.sending:
        return AppColors.primary.withOpacity(0.58);
      case ChatMessageDeliveryStatus.failed:
        return const Color(0xFFD96B6B);
      case ChatMessageDeliveryStatus.sent:
        return AppColors.primary;
    }
  }
}

class _MessageMetaInline extends StatelessWidget {
  final bool isMine;
  final String timeText;
  final ChatMessageDeliveryStatus deliveryStatus;

  const _MessageMetaInline({
    required this.isMine,
    required this.timeText,
    required this.deliveryStatus,
  });

  @override
  Widget build(BuildContext context) {
    const Color timeColor = Color(0xFF9E9E9E);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: [
          Text(
            timeText,
            style: const TextStyle(
              fontSize: 11,
              color: timeColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isMine) ...[
            const SizedBox(width: 6),
            _DeliveryIndicator(status: deliveryStatus),
          ],
        ],
      ),
    );
  }
}

class _DeliveryIndicator extends StatelessWidget {
  final ChatMessageDeliveryStatus status;

  const _DeliveryIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ChatMessageDeliveryStatus.sending:
        return const SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 1.6,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE0A100)),
          ),
        );
      case ChatMessageDeliveryStatus.failed:
        return const Icon(
          Icons.error_outline_rounded,
          size: 14,
          color: Color(0xFFD32F2F),
        );
      case ChatMessageDeliveryStatus.sent:
        return const Icon(
          Icons.done_all_rounded,
          size: 14,
          color: AppColors.primary,
        );
    }
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final Future<void> Function() onSend;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const _InputBar({
    required this.controller,
    required this.onSend,
    required this.onChanged,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        padding: const EdgeInsets.only(
          top: 10,
          bottom: 10,
          right: 16,
          left: 16,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // _BarIcon(
                //   icon: Icons.attach_file_rounded,
                //   onTap: () {},
                //   color: const Color(0xFF9E9E9E),
                // ),
                // const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color:
                          enabled
                              ? const Color(0xFFF5F5F5)
                              : const Color(0xFFEAEAEA),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE0E0E0),
                        width: 0.8,
                      ),
                    ),
                    child: TextField(
                      controller: controller,
                      enabled: enabled,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      maxLines: 4,
                      minLines: 1,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1A1A2E),
                      ),
                      decoration: const InputDecoration(
                        hintText: AppStrings.sendMessageNew,
                        hintTextDirection: TextDirection.rtl,
                        hintStyle: TextStyle(
                          color: Color(0xFFBBBBBB),
                          fontSize: 14,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: InputBorder.none,
                      ),
                      onTap: () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {});
                      },
                      onChanged: enabled ? onChanged : null,
                      onSubmitted: enabled ? (_) => onSend() : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: enabled ? onSend : null,
                  child: Opacity(
                    opacity: enabled ? 1 : 0.5,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primary],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BarIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _BarIcon({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF5F5F5),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 0.8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
