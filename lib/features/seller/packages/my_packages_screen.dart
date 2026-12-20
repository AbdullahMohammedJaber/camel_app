import 'package:flutter/material.dart';
import 'package:camel_market/features/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/core/data/response/auth/my_packages_response.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/features/customer/profile/profile_menue_item.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/managment/seller/packages/my_packages_cubit.dart';
import 'package:camel_market/managment/seller/packages/my_packages_state.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

const Color _activeColor = Color(0xff287A38);
const Color _activeBackground = Color(0xffEAF4ED);
const Color _expiredColor = Color(0xffB94A48);
const Color _expiredBackground = Color(0xffF7E8E8);

/// Two tabs: active packages (`GetMyActivePackages`) and all packages
/// (`GetMyPackages`). Each tab owns its cubit and loads on first build.
class MyPackagesScreen extends StatelessWidget {
  const MyPackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 60,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: arrowLift(context, AppStrings.myPackages),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(text: AppStrings.packagesTabActive),
              Tab(text: AppStrings.packagesTabAll),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider(
              create: (_) => MyPackagesCubit(activeOnly: true)..fetchPackages(),
              child: const _MyPackagesTab(
                emptyMessage: AppStrings.noActivePackagesCurrently,
              ),
            ),
            BlocProvider(
              create: (_) => MyPackagesCubit()..fetchPackages(),
              child: const _MyPackagesTab(
                emptyMessage: AppStrings.noMyPackagesCurrently,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyPackagesTab extends StatefulWidget {
  final String emptyMessage;

  const _MyPackagesTab({required this.emptyMessage});

  @override
  State<_MyPackagesTab> createState() => _MyPackagesTabState();
}

class _MyPackagesTabState extends State<_MyPackagesTab>
    with AutomaticKeepAliveClientMixin {
  // Keep each tab's list (and its cubit) alive when switching tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<MyPackagesCubit, MyPackagesState>(
      builder: (context, state) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: context.read<MyPackagesCubit>().fetchPackages,
          child: _buildBody(state),
        );
      },
    );
  }

  Widget _buildBody(MyPackagesState state) {
    if (state.status == RequestStatus.loading ||
        state.status == RequestStatus.initial) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ProfileCardSkeleton(rows: 3),
          SizedBox(height: 12),
          ProfileCardSkeleton(rows: 3),
        ],
      );
    }

    if (state.packages.isEmpty) {
      final failed = state.status == RequestStatus.failure;
      final message =
          failed ? state.error ?? AppStrings.error_try : widget.emptyMessage;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          EmptyState(
            icon:
                failed
                    ? Icons.error_outline_rounded
                    : Icons.workspace_premium_outlined,
            title: message,
            message: failed ? null : AppStrings.emptyListHint,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: state.packages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) => _PackageCard(package: state.packages[index]),
    );
  }
}

class _PackageCard extends StatelessWidget {
  final MyPackage package;

  const _PackageCard({required this.package});

  @override
  Widget build(BuildContext context) {
    final active = package.isActive;
    final rows =
        <_PackageRowData>[
          _PackageRowData(
            Icons.category_outlined,
            AppStrings.packageCategory,
            package.categoryName,
          ),
          _PackageRowData(
            Icons.event_available_outlined,
            AppStrings.packageStartDate,
            profileDate(package.startDate?.toLocal()),
          ),
          _PackageRowData(
            Icons.event_busy_outlined,
            AppStrings.packageEndDate,
            profileDate(package.endDate?.toLocal()),
          ),
          _PackageRowData(
            Icons.inventory_2_outlined,
            AppStrings.packageRemainingProducts,
            _remainingText,
          ),
        ].where((row) => row.value != null).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: profileCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.workspace_premium_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomText(
                  text: package.planName ?? AppStrings.packageUnnamed,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: active ? _activeBackground : _expiredBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(
                  text:
                      active
                          ? AppStrings.packageActive
                          : AppStrings.packageExpired,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? _activeColor : _expiredColor,
                ),
              ),
            ],
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: AppColors.border.withValues(alpha: 0.6)),
            const SizedBox(height: 4),
            for (final row in rows) _PackageRow(row),
          ],
        ],
      ),
    );
  }

  String? get _remainingText {
    final remaining = package.remaining;
    final limit = package.quantity;
    if (remaining == null) return null;
    if (limit == null) return '$remaining';
    return '$remaining / $limit';
  }
}

class _PackageRowData {
  final IconData icon;
  final String title;
  final String? value;

  const _PackageRowData(this.icon, this.title, this.value);
}

class _PackageRow extends StatelessWidget {
  final _PackageRowData data;

  const _PackageRow(this.data);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(data.icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          CustomText(
            text: data.title,
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
          const Spacer(),
          CustomText(
            text: data.value!,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ],
      ),
    );
  }
}
