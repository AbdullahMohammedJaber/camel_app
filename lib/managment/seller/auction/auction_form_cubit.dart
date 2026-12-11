import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camel_market/core/user_case_state/user_case_state.dart';
import 'package:camel_market/features/seller/root/root_seller_screen.dart';
import 'package:camel_market/features/seller/wallet/wallet_screen.dart';

import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'auction_form_state.dart';
import 'package:flutter/material.dart';

class AuctionFormCubit extends Cubit<AuctionFormState> {
  AuctionFormCubit() : super(AuctionFormState.initial());

  static const int maxImages = 6;

  void updateTitle(String v) => emit(state.copyWith(title: v));
  void updateAddress(String v) => emit(state.copyWith(address: v));

  void updateDescription(String v) => emit(state.copyWith(description: v));

  void updateStartingPrice(String v) => emit(state.copyWith(startingPrice: v));

  void updateMinimumBidIncrement(String v) =>
      emit(state.copyWith(minimumBidIncrement: v));

  final ImagePicker _picker = ImagePicker();

  Future<void> selectGallery() async {
    if (state.images.length >= maxImages) return;

    final List<XFile> files = await _picker.pickMultiImage();

    if (files.isEmpty) return;

    final current = List<File>.from(state.images);

    for (final file in files) {
      if (current.length >= maxImages) break;
      current.add(File(file.path));
    }

    emit(state.copyWith(images: current));
  }

  Future<void> selectCamera() async {
    if (state.images.length >= maxImages) return;

    final XFile? file = await _picker.pickImage(source: ImageSource.camera);

    if (file != null) {
      final updated = List<File>.from(state.images)..add(File(file.path));

      emit(state.copyWith(images: updated));
    }
  }

  void removeImage(int index) {
    final updated = List<File>.from(state.images)..removeAt(index);

    emit(state.copyWith(images: updated));
  }

  Future<void> submit(BuildContext context, {int? planId}) async {
    final body = {
      "Title": state.title,
      "Description": state.description,
      "Address": state.address,
      "Start_Price": state.startingPrice,
      if (planId != null) "FeaturePlanId": planId,
    };
    emit(state.copyWith(isSubmitting: true));
    final result = await UserCaseState().auctionSellerUserCase.addAuction(
      dataAuction: body,
      images: state.images,
    );
    result.handle(
      onSuccess: (data) {
        showMessage(AppStrings.doneAddAuctionBnjah, value: true);
        toRemoveAll(RootSellerScreen());
        emit(state.copyWith(isSubmitting: false, actionSuccess: true));
      },
      onFailed: (message, code) {
        emit(state.copyWith(isSubmitting: false, actionSuccess: true));
        // 403 (ACCOUNT_NOT_VERIFIED) is handled globally in DioClient.
        if (code == 403) return;
        showMessage(message, value: false);
        if (code == 407 || message.contains(AppStrings.balanceNotKafy)) {
          ToWithFade(context, const WalletScreen());
        }
      },
      onNoInternet: () {
        emit(state.copyWith(isSubmitting: false, actionSuccess: true));
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  void resetActionState() {
    emit(state.copyWith(actionSuccess: false));
  }
}
