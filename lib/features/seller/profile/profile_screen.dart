import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/seller/profile/section_image.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_by_role.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';

/// Width at which the page splits into two columns (tablets / landscape).
const double _twoColumnBreakpoint = 840;

class ProdileSellerScreen extends StatefulWidget {
  const ProdileSellerScreen({super.key});

  @override
  State<ProdileSellerScreen> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProdileSellerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    context.read<HomeSellerCubit>().detailsSeller();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<HomeSellerCubit>().detailsSeller();
  }

  @override
  Widget build(BuildContext context) {
    final role = HelperAuth().getUser()?.data?.role;
    final showImageSection = role.isStoreOwnerRole || role.isStableOwnerRole;

    final summary = <Widget>[
      if (showImageSection) ...[
        const SectionImageSeller(),
        const SizedBox(height: 20),
      ],
      const SellerProfileByRole(),
    ];
    const menu = SellerProfileMenuSection();

    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= _twoColumnBreakpoint;
              final gutter = constraints.maxWidth < 360 ? 12.0 : 16.0;

              final content =
                  wide
                      ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: summary,
                            ),
                          ),
                          const SizedBox(width: 24),
                          const Expanded(flex: 5, child: menu),
                        ],
                      )
                      : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [...summary, const SizedBox(height: 24), menu],
                      );

              return RefreshIndicator(
                onRefresh: _refresh,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 1100 : 640),
                      child: content,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
