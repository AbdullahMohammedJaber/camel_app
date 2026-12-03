import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/features/seller/live/live_brodcast_seller.dart';
import 'package:camel_market/features/seller/live/live_create.dart';
import 'package:camel_market/managment/seller/live/live_seller_cubit.dart';
import 'package:camel_market/managment/seller/live/live_seller_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SellerLiveFlowPage extends StatelessWidget {
  final LiveResponseItem? existingLive;

  const SellerLiveFlowPage({super.key, this.existingLive});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = SellerLiveCubit();
        final live = existingLive;
        if (live != null) {
          cubit.joinExistingLive(live);
        } else {
          cubit.initPreview();
        }
        return cubit;
      },
      child: BlocBuilder<SellerLiveCubit, SellerLiveState>(
        builder: (context, state) {
          final isLiveScreen =
              state.status == SellerLiveStatus.live && state.isJoined;

          if (isLiveScreen) {
            return const SellerLiveBroadcastPage();
          }

          if (existingLive != null) {
            return _JoinExistingLiveView(
              state: state,
              onRetry:
                  () => context.read<SellerLiveCubit>().joinExistingLive(
                    existingLive!,
                  ),
            );
          }

          return const LiveCreatePage();
        },
      ),
    );
  }
}

class _JoinExistingLiveView extends StatelessWidget {
  final SellerLiveState state;
  final VoidCallback onRetry;

  const _JoinExistingLiveView({required this.state, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final error = state.errorMessage;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        appBar: AppBar(elevation: 0, toolbarHeight: 0),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error == null || error.isEmpty) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 18),
                    const Text(
                      'جاري فتح البث المباشر...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF242424),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ] else ...[
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 52,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF242424),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: onRetry,
                        child: const Text(AppStrings.retryTryAgain),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
