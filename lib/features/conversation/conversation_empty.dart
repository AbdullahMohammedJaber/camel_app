// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class ConversationEmpty extends StatelessWidget {
  const ConversationEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.chat_bubble_outline_rounded,
      title: AppStrings.noNoConversationsHalyA,
      message: AppStrings.browseMarketsContactMaSellers,
    );
  }
}
