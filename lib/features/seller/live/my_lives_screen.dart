// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/seller/live/root_live_seller.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/managment/seller/live/my_lives_cubit.dart';
import 'package:camel_market/managment/seller/live/my_lives_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_form_faild.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/error_screen.dart';

class MyLivesScreen extends StatelessWidget {
  const MyLivesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyLivesCubit()..fetchLives(refresh: true),
      child: const _MyLivesView(),
    );
  }
}

class _MyLivesView extends StatefulWidget {
  const _MyLivesView();

  @override
  State<_MyLivesView> createState() => _MyLivesViewState();
}

class _MyLivesViewState extends State<_MyLivesView> {
  final ScrollController _controller = ScrollController();

  MyLivesCubit get cubit => context.read<MyLivesCubit>();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (_controller.position.pixels >=
        _controller.position.maxScrollExtent - 220) {
      cubit.fetchLives();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, toolbarHeight: 0),
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: cubit.refresh,
          child: CustomScrollView(
            controller: _controller,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    SizedBox(height: hi * 0.02),
                    arrowLift(context, 'بثوثي المباشرة'),
                    SizedBox(height: hi * 0.02),
                    _SearchBar(onChanged: cubit.onSearch),
                    const SizedBox(height: 14),
                    const _StatusTabs(),
                    const SizedBox(height: 10),
                    Divider(thickness: 1, color: AppColors.border),
                  ],
                ),
              ),
              BlocBuilder<MyLivesCubit, MyLivesState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => const _LiveCardShimmer(),
                          childCount: 6,
                        ),
                      ),
                    );
                  }

                  if (state.error != null) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppErrorWidget(
                        title: state.error,
                        onRetry: () => cubit.fetchLives(refresh: true),
                      ),
                    );
                  }

                  if (state.lives.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyLivesView(),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _MyLiveCard(live: state.lives[index]),
                        );
                      }, childCount: state.lives.length),
                    ),
                  );
                },
              ),
              BlocBuilder<MyLivesCubit, MyLivesState>(
                builder: (context, state) {
                  if (!state.isLoadingMore) {
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  }

                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 22)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: CustomTextFormField(
        hint: AppStrings.search,
        onChanged: onChanged,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [SvgPicture.asset(AppAssets.searchNormal)],
          ),
        ),
      ),
    );
  }
}

class _StatusTabs extends StatelessWidget {
  const _StatusTabs();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyLivesCubit, MyLivesState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _StatusChip(
                title: AppStrings.all,
                isSelected: state.status == MyLiveStatusFilter.all,
                onTap:
                    () => context.read<MyLivesCubit>().changeStatus(
                      MyLiveStatusFilter.all,
                    ),
              ),
              const SizedBox(width: 8),
              _StatusChip(
                title: AppStrings.liveStreamAlnsht,
                isSelected: state.status == MyLiveStatusFilter.active,
                onTap:
                    () => context.read<MyLivesCubit>().changeStatus(
                      MyLiveStatusFilter.active,
                    ),
              ),
              const SizedBox(width: 8),
              _StatusChip(
                title: AppStrings.liveStreamAlmnthy,
                isSelected: state.status == MyLiveStatusFilter.ended,
                onTap:
                    () => context.read<MyLivesCubit>().changeStatus(
                      MyLiveStatusFilter.ended,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: CustomText(
            text: title,
            color: isSelected ? Colors.white : AppColors.black,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _MyLiveCard extends StatelessWidget {
  final LiveResponseItem live;

  const _MyLiveCard({required this.live});

  @override
  Widget build(BuildContext context) {
    final isActive = live.isActive == true;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isActive ? () => _openLive(context) : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F1F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.live_tv_rounded,
                  color: isActive ? AppColors.primary : Colors.grey,
                  size: 34,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(
                          child: CustomText(
                            text: live.liveName ?? AppStrings.liveLive,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            color: AppColors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _LiveStatusBadge(isActive: isActive),
                      ],
                    ),
                    const SizedBox(height: 8),
                    CustomText(
                      text: live.liveDescription ?? '',
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      color: const Color(0xFF555555),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          color: Color(0xFF8C8C8C),
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: CustomText(
                            text: _formatStartedAt(live.startedAt),
                            textAlign: TextAlign.right,
                            color: const Color(0xFF777777),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLive(BuildContext context) {
    if (live.channelName?.trim().isEmpty ?? true) {
      showMessage('تعذر فتح البث، اسم القناة غير متوفر', value: false);
      return;
    }

    ToWithFade(context, SellerLiveFlowPage(existingLive: live));
  }

  String _formatStartedAt(DateTime? value) {
    if (value == null) return '--';

    String twoDigits(int number) => number.toString().padLeft(2, '0');

    final date = value.toLocal();
    return '${date.year}/${twoDigits(date.month)}/${twoDigits(date.day)} - '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }
}

class _LiveStatusBadge extends StatelessWidget {
  final bool isActive;

  const _LiveStatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color:
            isActive
                ? AppColors.primary.withOpacity(0.14)
                : Colors.grey.withOpacity(0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: CustomText(
        text:
            isActive
                ? AppStrings.liveStreamAlnsht
                : AppStrings.liveStreamAlmnthy,
        color: isActive ? AppColors.primary : Colors.grey.shade700,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _EmptyLivesView extends StatelessWidget {
  const _EmptyLivesView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.live_tv_outlined, color: Colors.grey, size: 58),
            SizedBox(height: 12),
            CustomText(
              text: 'لا توجد بثوث مباشرة حالياً',
              color: Colors.grey,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveCardShimmer extends StatelessWidget {
  const _LiveCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: const Color(0xFFECECEC),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 14,
                  width: 160,
                  color: const Color(0xFFECECEC),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 12,
                  width: 220,
                  color: const Color(0xFFECECEC),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 12,
                  width: 120,
                  color: const Color(0xFFECECEC),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
