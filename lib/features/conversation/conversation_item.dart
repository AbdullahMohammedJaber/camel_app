import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/chat/conversation_response.dart';
import 'package:camel_market/managment/conversation/chat_cubit.dart';

import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/features/conversation/chat_screen.dart';
import 'package:camel_market/main.dart';
import 'package:shimmer/shimmer.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ConversationItem extends StatelessWidget {
  final ConversationItemResponse conversationItemResponse;
  const ConversationItem({super.key, required this.conversationItemResponse});

  @override
  Widget build(BuildContext context) {
    final unreadCount = conversationItemResponse.un_Read_Messages?.toInt() ?? 0;

    return GestureDetector(
      onTap: () async {
        if (conversationItemResponse.id == null) return;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => ChatScreen(
                  entryType: ChatEntryType.fromConversationList,
                  conversationId: conversationItemResponse.id!,
                  sellerName:
                      (conversationItemResponse.name ?? AppStrings.nameUser)
                          .toString(),
                  sellerPhone: conversationItemResponse.phone,
                ),
          ),
        );

        if (!context.mounted) return;
        await context.read<ChatCubit>().fetchChats();
      },
      child: Container(
        height: hi * 0.09,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage(AppAssets.test),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: wi * 0.02),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: conversationItemResponse.name ?? AppStrings.nameUser,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.black,
                  ),
                  SizedBox(height: hi * 0.01),
                  CustomText(
                    text: conversationItemResponse.lastMessage ?? "",
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xff7A7A7A),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (unreadCount > 0) ...[
                    Container(
                      height: 22,
                      width: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.error,
                      ),
                      child: Center(
                        child: CustomText(
                          text: unreadCount.toString(),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: hi * 0.01),
                  ],
                  CustomText(
                    text: ChatDateFormatter.format(
                      conversationItemResponse.lastMessageDate!,
                    ),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xff7A7A7A),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatDateFormatter {
  static String format(DateTime? date) {
    if (date == null) return "";

    final now = DateTime.now();
    final localDate = date;

    final diff = now.difference(localDate);

    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(localDate.year, localDate.month, localDate.day);

    final dayDiff = today.difference(messageDay).inDays;

    if (diff.inMinutes < 1) {
      return AppStrings.now;
    }

    if (diff.inMinutes < 60) {
      return AppStrings.sinceValueMinute(diff.inMinutes);
    }

    if (dayDiff == 0) {
      return _formatTime(localDate);
    }

    if (dayDiff == 1) {
      return AppStrings.yesterday;
    }

    if (dayDiff < 7) {
      return _weekdayName(localDate.weekday);
    }

    return "${localDate.day}/${localDate.month}/${localDate.year}";
  }

  static String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? AppStrings.m : AppStrings.s;

    return "$hour:$minute $period";
  }

  static String _weekdayName(int day) {
    switch (day) {
      case DateTime.saturday:
        return AppStrings.saturday;
      case DateTime.sunday:
        return AppStrings.sunday;
      case DateTime.monday:
        return AppStrings.monday;
      case DateTime.tuesday:
        return AppStrings.tuesday;
      case DateTime.wednesday:
        return AppStrings.wednesday;
      case DateTime.thursday:
        return AppStrings.thursday;
      case DateTime.friday:
        return AppStrings.friday;
      default:
        return "";
    }
  }
}

class ConversationItemShimmer extends StatelessWidget {
  const ConversationItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: hi * 0.09,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            /// avatar
            Container(
              height: 60,
              width: 60,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),

            SizedBox(width: wi * 0.02),

            /// text area
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 12, width: 120, color: Colors.white),
                  SizedBox(height: hi * 0.01),
                  Container(height: 10, width: 180, color: Colors.white),
                ],
              ),
            ),

            /// right side
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  height: 22,
                  width: 22,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: hi * 0.01),
                Container(height: 10, width: 40, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
