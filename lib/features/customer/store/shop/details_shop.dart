// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/features/customer/auction/widget/auction_items.dart';
import 'package:camel_market/features/conversation/chat_screen.dart';
import 'package:camel_market/features/customer/store/product/widget/product_item.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_cubit.dart';
import 'package:camel_market/managment/customer/shop/shop_customer_state.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/enum.dart';
import 'package:camel_market/features/customer/store/shop/widget/data_store_widget.dart';
import 'package:camel_market/features/customer/store/shop/widget/header_image_shop.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/widgets/error_screen.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/guest_guard.dart';

class DetailsShopScreen extends StatefulWidget {
  final String userId;

  const DetailsShopScreen({super.key, required this.userId});

  @override
  State<DetailsShopScreen> createState() => _DetailsShopScreenState();
}

class _DetailsShopScreenState extends State<DetailsShopScreen> {
  int _selectedTabIndex = 0;
  final ScrollController _controller = ScrollController();
  final ScrollController _auctionsController = ScrollController();
  final ScrollController _productsController = ScrollController();

  @override
  void initState() {
    super.initState();

    final cubit = context.read<ShopCustomerCubit>();
    cubit.fetchShopDetails(widget.userId);
    cubit.fetchStoreAuctions(userId: widget.userId, refresh: true);
    _auctionsController.addListener(_onAuctionsScroll);
    _productsController.addListener(_onProductsScroll);
  }

  void _onAuctionsScroll() {
    if (!_auctionsController.hasClients) return;

    final position = _auctionsController.position;
    if (position.pixels < position.maxScrollExtent - 250) return;

    context.read<ShopCustomerCubit>().fetchStoreAuctions(userId: widget.userId);
  }

  void _onProductsScroll() {
    if (!_productsController.hasClients) return;

    final position = _productsController.position;
    if (position.pixels < position.maxScrollExtent - 250) return;

    context.read<ShopCustomerCubit>().fetchStoreProducts(userId: widget.userId);
  }

  void _selectTab(int index) {
    if (_selectedTabIndex == index) return;

    setState(() => _selectedTabIndex = index);

    final cubit = context.read<ShopCustomerCubit>();

    if (index == 0) {
      if (_auctionsController.hasClients) {
        _auctionsController.jumpTo(0);
      }
      cubit.fetchStoreAuctions(userId: widget.userId, refresh: true);
    } else {
      if (_productsController.hasClients) {
        _productsController.jumpTo(0);
      }
      cubit.fetchStoreProducts(userId: widget.userId, refresh: true);
    }
  }

  @override
  void dispose() {
    _auctionsController
      ..removeListener(_onAuctionsScroll)
      ..dispose();
    _productsController
      ..removeListener(_onProductsScroll)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopCustomerCubit, ShopCustomerState>(
      builder: (context, state) {
        if (state.detailsStatus == RequestStatus.loading) {
          return const ShopDetailsShimmer();
        }

        if (state.detailsStatus == RequestStatus.failure) {
          return AppErrorWidget(
            onRetry: () {
              context.read<ShopCustomerCubit>().fetchShopDetails(widget.userId);
            },
            title: state.detailsError,
          );
        }

        final shop = state.shopDetails?.data;

        if (shop == null) {
          return AppErrorWidget(
            onRetry: () {
              context.read<ShopCustomerCubit>().fetchShopDetails(widget.userId);
            },
            title: AppStrings.failedLoadingDetailsStore,
          );
        }

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              controller: _controller,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  HeaderShopImage(
                    coverImage: shop.coverImage,
                    logoImage: shop.logo ?? shop.image,
                    storeName: shop.displayName,
                  ),

                  SizedBox(height: hi * 0.02),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _button(
                        AppAssets.report,
                        "",
                        const Color(0xFF3A2F23),
                        onTap: () {
                          if (!requireLogin(context)) return;
                          _showReportBottomSheet(
                            sellerId: shop.userId ?? widget.userId,
                          );
                        },
                      ),

                      const SizedBox(width: 8),
                      _button(
                        AppAssets.chat,
                        onTap: () {
                          if (!requireLogin(context)) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ChatScreen(
                                    sellerId: shop.userId,
                                    entryType: ChatEntryType.fromProduct,
                                    sellerName: shop.displayName ?? "",
                                    sellerPhone: _cleanPhone(
                                      shop.displayPhone ?? shop.whatsappNumber,
                                    ),
                                  ),
                            ),
                          );
                        },
                        AppStrings.message,
                        AppColors.primary,
                      ),
                    ],
                  ),

                  SizedBox(height: hi * 0.03),

                  dataStore(
                    location: shop.storeAddress,
                    city: shop.storeCity,
                    name: shop.displayName,
                    phone: shop.displayPhone,
                    whatsapp: shop.whatsappNumber,
                    description: shop.description,
                  ),

                  const SizedBox(height: 25),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            AppStrings.auctions,
                            "${shop.totalAuctions ?? shop.allAuctions ?? shop.openAuctions ?? 0}",
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            AppStrings.products2,
                            "${shop.productsCount ?? 0}",
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            AppStrings.liveLive,
                            "${shop.totalLives ?? shop.allLives ?? shop.activeLiveStreams ?? 0}",
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _tab(
                        AppStrings.auctionsValue(
                          shop.totalAuctions ??
                              shop.allAuctions ??
                              shop.openAuctions ??
                              0,
                        ),
                        _selectedTabIndex == 0,
                        () => _selectTab(0),
                      ),
                      const SizedBox(width: 10),
                      _tab(
                        AppStrings.productsValue(shop.productsCount ?? 0),
                        _selectedTabIndex == 1,
                        () => _selectTab(1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  _buildTabContent(state),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String? _cleanPhone(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }

  Widget _button(String icon, String text, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(22),
          color: color.withOpacity(0.1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(icon, color: color),
            if (text.isNotEmpty) ...[
              const SizedBox(width: 5),
              Text(text, style: TextStyle(color: color)),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showReportBottomSheet({required String sellerId}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ComplaintBottomSheet(sellerId: sellerId),
    );
  }

  Widget _tab(String title, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xffFFF2CC) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xffD4A017)),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? const Color(0xFF3A2F23) : AppColors.black,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(ShopCustomerState state) {
    if (_selectedTabIndex == 0) {
      return _buildAuctionsContent(state);
    }

    return _buildProductsContent(state);
  }

  Widget _buildAuctionsContent(ShopCustomerState state) {
    if (state.storeAuctionsStatus == RequestStatus.loading &&
        state.storeAuctions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.storeAuctionsStatus == RequestStatus.failure &&
        state.storeAuctions.isEmpty) {
      return AppErrorWidget(
        title: state.storeAuctionsError,
        onRetry:
            () => context.read<ShopCustomerCubit>().fetchStoreAuctions(
              userId: widget.userId,
              refresh: true,
            ),
      );
    }

    if (state.storeAuctions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CustomText(text: AppStrings.noDataAuction)),
      );
    }

    final itemCount =
        state.storeAuctions.length + (state.storeAuctionsLoadingMore ? 1 : 0);

    return SizedBox(
      height: hi * 0.52,
      child: ListView.builder(
        controller: _auctionsController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(start: 12),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index >= state.storeAuctions.length) {
            return const SizedBox(
              width: 80,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          return AuctionItem(auctionCustomer: state.storeAuctions[index]);
        },
      ),
    );
  }

  Widget _buildProductsContent(ShopCustomerState state) {
    if (state.storeProductsStatus == RequestStatus.loading &&
        state.storeProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.storeProductsStatus == RequestStatus.failure &&
        state.storeProducts.isEmpty) {
      return AppErrorWidget(
        title: state.storeProductsError,
        onRetry:
            () => context.read<ShopCustomerCubit>().fetchStoreProducts(
              userId: widget.userId,
              refresh: true,
            ),
      );
    }

    if (state.storeProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CustomText(text: AppStrings.noDataProduct)),
      );
    }

    final itemCount =
        state.storeProducts.length + (state.storeProductsLoadingMore ? 1 : 0);

    return SizedBox(
      height: hi * 0.48,
      child: ListView.builder(
        controller: _productsController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(start: 12),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index >= state.storeProducts.length) {
            return const SizedBox(
              width: 80,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          return ProductItem(productCustomer: state.storeProducts[index]);
        },
      ),
    );
  }
}

class _ComplaintBottomSheet extends StatefulWidget {
  final String sellerId;

  const _ComplaintBottomSheet({required this.sellerId});

  @override
  State<_ComplaintBottomSheet> createState() => _ComplaintBottomSheetState();
}

class _ComplaintBottomSheetState extends State<_ComplaintBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  _ComplaintType _selectedType = _ComplaintType.fraud;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) {
      showMessage('يرجى إدخال عنوان ووصف الشكوى', value: false);
      return;
    }

    setState(() => _isSubmitting = true);

    final result = await DioClient().request<Map<String, dynamic>>(
      path: ApiService.createComplaint,
      method: 'POST',
      data: {
        'title': title,
        'description': description,
        'type': _selectedType.value,
        'seller_Id': widget.sellerId,
      },
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    result.handle(
      onSuccess: (data) {
        Navigator.pop(context);
        final message =
            (data['message'] ?? data['data'] ?? 'تم إرسال الشكوى بنجاح')
                .toString();
        showMessage(message, value: true);
      },
      onFailed: (message, code) {
        showMessage(
          message.isNotEmpty ? message : AppStrings.error_try,
          value: false,
        );
      },
      onNoInternet: () {
        showMessage(AppStrings.noInternet, value: false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(36, 30, 36, 42),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    height: 10,
                    width: 78,
                    decoration: BoxDecoration(
                      color: const Color(0xff9E9E9E),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'إضافة شكوى',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Color(0xff2D2D2D),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const _ComplaintFieldLabel(text: 'سبب الشكوى'),
                const SizedBox(height: 10),
                _ComplaintTypeDropdown(
                  value: _selectedType,
                  enabled: !_isSubmitting,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedType = value);
                  },
                ),
                const SizedBox(height: 18),
                const _ComplaintFieldLabel(text: 'عنوان الشكوى'),
                const SizedBox(height: 10),
                _ComplaintTextField(
                  controller: _titleController,
                  hintText: 'اكتب عنوان الشكوى...',
                ),
                const SizedBox(height: 18),
                const _ComplaintFieldLabel(text: 'وصف الشكوى'),
                const SizedBox(height: 10),
                _ComplaintTextField(
                  controller: _descriptionController,
                  hintText: 'اكتب تفاصيل الشكوى...',
                  minLines: 4,
                  maxLines: 4,
                ),
                const SizedBox(height: 34),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _ReportSheetButton(
                        title: 'إرسال الشكوى',
                        color: AppColors.primary,
                        textColor: AppColors.white,
                        isLoading: _isSubmitting,
                        onTap: _isSubmitting ? null : _submit,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _ReportSheetButton(
                        title: AppStrings.cancel,
                        color: AppColors.white,
                        textColor: AppColors.secondary,
                        borderColor: AppColors.border,
                        onTap:
                            _isSubmitting ? null : () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _ComplaintType {
  fraud(1, 'احتيال'),
  badQuality(2, 'جودة سيئة'),
  fakeInformation(3, 'معلومات غير صحيحة'),
  delay(4, 'تأخير'),
  other(5, 'أخرى');

  final int value;
  final String label;

  const _ComplaintType(this.value, this.label);
}

class _ComplaintTypeDropdown extends StatelessWidget {
  final _ComplaintType value;
  final ValueChanged<_ComplaintType?> onChanged;
  final bool enabled;

  const _ComplaintTypeDropdown({
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<_ComplaintType>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items:
          _ComplaintType.values.map((type) {
            return DropdownMenuItem<_ComplaintType>(
              value: type,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  type.label,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            );
          }).toList(),
      onChanged: enabled ? onChanged : null,
    );
  }
}

class _ComplaintFieldLabel extends StatelessWidget {
  final String text;

  const _ComplaintFieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          color: Color(0xff4A4A4A),
          fontSize: 20,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class _ComplaintTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int minLines;
  final int maxLines;

  const _ComplaintTextField({
    required this.controller,
    required this.hintText,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hintText,
        hintTextDirection: TextDirection.rtl,
        hintStyle: const TextStyle(color: Color(0xff8D8D8D), fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

class _ReportSheetButton extends StatelessWidget {
  final String title;
  final Color color;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool isLoading;

  const _ReportSheetButton({
    required this.title,
    required this.color,
    required this.textColor,
    required this.onTap,
    this.borderColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: borderColor == null ? null : Border.all(color: borderColor!),
        ),
        alignment: Alignment.center,
        child:
            isLoading
                ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: AppColors.white,
                    strokeWidth: 2.4,
                  ),
                )
                : Text(
                  title,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xffE9EDF1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(title),
        ],
      ),
    );
  }
}

class ShopDetailsShimmer extends StatelessWidget {
  const ShopDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    Widget shimmerBox({double? height, double? width, BorderRadius? radius}) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: radius ?? BorderRadius.circular(12),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              shimmerBox(
                height: hi * 0.25,
                width: double.infinity,
                radius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              SizedBox(height: hi * 0.02),
              shimmerBox(height: 20, width: 150),
              SizedBox(height: hi * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  shimmerBox(height: 38, width: 52),
                  const SizedBox(width: 8),
                  shimmerBox(height: 38, width: 90),
                  const SizedBox(width: 8),
                  shimmerBox(height: 38, width: 90),
                ],
              ),
              SizedBox(height: hi * 0.04),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: shimmerBox(height: 85)),
                    const SizedBox(width: 10),
                    Expanded(child: shimmerBox(height: 85)),
                    const SizedBox(width: 10),
                    Expanded(child: shimmerBox(height: 85)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
