import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/managment/customer/wallet/bills_cubit.dart';
import 'package:camel_market/managment/customer/wallet/bills_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BillsCubit()..loadBills(),
      child: const _BillsView(),
    );
  }
}

class _BillsView extends StatefulWidget {
  const _BillsView();

  @override
  State<_BillsView> createState() => _BillsViewState();
}

class _BillsViewState extends State<_BillsView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                arrowLift(context, AppStrings.bills),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                Expanded(
                  child: BlocBuilder<BillsCubit, BillsState>(
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (state.error != null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: CustomText(
                              text: state.error!,
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      if (state.bills.isEmpty) {
                        return const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: AppStrings.noNoFwatyr,
                          message: AppStrings.emptyListHint,
                        );
                      }

                      return ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
                        itemBuilder: (context, index) {
                          return _AnimatedBillCard(
                            index: index,
                            bill: state.bills[index],
                          );
                        },
                        separatorBuilder:
                            (context, index) => const SizedBox(height: 22),
                        itemCount: state.bills.length,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedBillCard extends StatelessWidget {
  final int index;
  final BillModel bill;

  const _AnimatedBillCard({required this.index, required this.bill});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + (index * 70).clamp(0, 420)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: _BillCard(bill: bill),
    );
  }
}

class _BillCard extends StatelessWidget {
  final BillModel bill;

  const _BillCard({required this.bill});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomText(
                  text: _formatRiyal(bill.total),
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CustomText(
                    text: bill.invoiceNumber,
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  const SizedBox(height: 2),
                  CustomText(
                    text: bill.date,
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 19),
          ...bill.items.map((item) => _BillProductRow(item: item)),
        ],
      ),
    );
  }

  String _formatRiyal(double value) {
    final amount = value
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
    return AppStrings.riyalAmount(amount);
  }
}

class _BillProductRow extends StatelessWidget {
  final BillLineItem item;

  const _BillProductRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: CustomText(
              text: _formatRiyal(item.price),
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
          CustomText(
            text: item.productName,
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ],
      ),
    );
  }

  String _formatRiyal(double value) {
    final amount = value
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
    return AppStrings.riyalAmount(amount);
  }
}
