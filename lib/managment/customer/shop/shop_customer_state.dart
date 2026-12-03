import 'package:camel_market/core/data/response/auction/auction_customer_response.dart';
import 'package:camel_market/core/data/response/product/product_customer_response.dart';
import 'package:camel_market/core/data/response/shop/details_shop_response.dart';
import 'package:camel_market/core/data/response/shop/shop_response.dart';
import 'package:camel_market/util/enum.dart';

class ShopCustomerState {
  final RequestStatus status;
  final List<ShopItemRes> shops;
  final bool hasMore;
  final bool isLoadingMore;
  final String? error;

  final RequestStatus detailsStatus;
  final ShopDetailsResponse? shopDetails;
  final String? detailsError;

  final RequestStatus storeProductsStatus;
  final List<ProductCustomer> storeProducts;
  final bool storeProductsHasMore;
  final bool storeProductsLoadingMore;
  final String? storeProductsError;

  final RequestStatus storeAuctionsStatus;
  final List<AuctionCustomer> storeAuctions;
  final bool storeAuctionsHasMore;
  final bool storeAuctionsLoadingMore;
  final String? storeAuctionsError;

  const ShopCustomerState({
    this.status = RequestStatus.initial,
    this.shops = const [],
    this.hasMore = true,
    this.isLoadingMore = false,
    this.error,

    this.detailsStatus = RequestStatus.initial,
    this.shopDetails,
    this.detailsError,

    this.storeProductsStatus = RequestStatus.initial,
    this.storeProducts = const [],
    this.storeProductsHasMore = true,
    this.storeProductsLoadingMore = false,
    this.storeProductsError,

    this.storeAuctionsStatus = RequestStatus.initial,
    this.storeAuctions = const [],
    this.storeAuctionsHasMore = true,
    this.storeAuctionsLoadingMore = false,
    this.storeAuctionsError,
  });

  ShopCustomerState copyWith({
    RequestStatus? status,
    List<ShopItemRes>? shops,
    bool? hasMore,
    bool? isLoadingMore,
    String? error,

    RequestStatus? detailsStatus,
    ShopDetailsResponse? shopDetails,
    String? detailsError,
    bool clearDetailsError = false,

    RequestStatus? storeProductsStatus,
    List<ProductCustomer>? storeProducts,
    bool? storeProductsHasMore,
    bool? storeProductsLoadingMore,
    String? storeProductsError,
    bool clearStoreProductsError = false,

    RequestStatus? storeAuctionsStatus,
    List<AuctionCustomer>? storeAuctions,
    bool? storeAuctionsHasMore,
    bool? storeAuctionsLoadingMore,
    String? storeAuctionsError,
    bool clearStoreAuctionsError = false,
  }) {
    return ShopCustomerState(
      status: status ?? this.status,
      shops: shops ?? this.shops,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error ?? this.error,

      detailsStatus: detailsStatus ?? this.detailsStatus,
      shopDetails: shopDetails ?? this.shopDetails,
      detailsError:
          clearDetailsError ? null : (detailsError ?? this.detailsError),

      storeProductsStatus: storeProductsStatus ?? this.storeProductsStatus,
      storeProducts: storeProducts ?? this.storeProducts,
      storeProductsHasMore: storeProductsHasMore ?? this.storeProductsHasMore,
      storeProductsLoadingMore:
          storeProductsLoadingMore ?? this.storeProductsLoadingMore,
      storeProductsError:
          clearStoreProductsError
              ? null
              : (storeProductsError ?? this.storeProductsError),

      storeAuctionsStatus: storeAuctionsStatus ?? this.storeAuctionsStatus,
      storeAuctions: storeAuctions ?? this.storeAuctions,
      storeAuctionsHasMore: storeAuctionsHasMore ?? this.storeAuctionsHasMore,
      storeAuctionsLoadingMore:
          storeAuctionsLoadingMore ?? this.storeAuctionsLoadingMore,
      storeAuctionsError:
          clearStoreAuctionsError
              ? null
              : (storeAuctionsError ?? this.storeAuctionsError),
    );
  }
}
