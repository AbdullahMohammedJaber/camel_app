import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camel_market/features/seller/home/analyze_data_widget.dart';
import 'package:camel_market/features/seller/profile/widgets/advertiser_profile.dart';
import 'package:camel_market/features/seller/profile/widgets/stable_owner_profile.dart';
import 'package:camel_market/features/seller/profile/widgets/store_owner_profile.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/managment/seller/home/home_seller_cubit.dart';
import 'package:camel_market/managment/seller/home/home_seller_state.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/util/widgets/error_screen.dart';

class SellerProfileByRole extends StatelessWidget {
  const SellerProfileByRole({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeSellerCubit, HomeSellerState>(
      builder: (context, state) {
        if (state.dataSellerRequestStatus == RequestStatus.loading) {
          return const DashboardStatCardShimmer();
        }

        if (state.dataSellerRequestStatus == RequestStatus.failure) {
          return AppErrorWidget(
            title: state.error ?? AppStrings.error_try,
            onRetry: () {
              context.read<HomeSellerCubit>().detailsSeller();
            },
          );
        }

        final data = state.dataSellerResponse?.data;
        if (data == null) return const SizedBox.shrink();

        if (HelperAuth().getUser()!.data!.role.isStableOwnerRole) {
          return StableOwnerProfile(data: data);
        }

        if (HelperAuth().getUser()!.data!.role.isAdvertiserRole) {
          return AdvertiserProfile(data: data);
        } else if (HelperAuth().getUser()!.data!.role.isStoreOwnerRole) {
          return StoreOwnerProfile(data: data);
        }

        return StoreOwnerProfile(data: data);
      },
    );
  }
}
