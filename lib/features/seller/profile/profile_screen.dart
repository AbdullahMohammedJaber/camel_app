import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/seller/profile/section_image.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_components.dart';
import 'package:camel_market/features/seller/profile/widgets/seller_profile_by_role.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/enum.dart';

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
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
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

  @override
  Widget build(BuildContext context) {
    final role = HelperAuth().getUser()?.data?.role;
    final showImageSection = role.isStoreOwnerRole || role.isStableOwnerRole;

    return Scaffold(
      appBar: AppBar(toolbarHeight: 1),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: hi * 0.04),
                if (showImageSection) ...[
                  const SectionImageSeller(),
                  SizedBox(height: hi * 0.02),
                ],
                const SellerProfileByRole(),
                const SellerProfileMenuSection(),
                SizedBox(height: hi * 0.02),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
