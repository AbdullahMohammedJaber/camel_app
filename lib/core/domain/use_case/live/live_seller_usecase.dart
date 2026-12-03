import 'package:camel_market/core/domain/repo/live/live_seller_repo.dart';
import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/core/server/result.dart';

class LiveSellerUsecase {
  LiveSellerRepoImpl liveSellerRepoImpl;
  LiveSellerUsecase(this.liveSellerRepoImpl);

  Future<ApiResult<Map<String, dynamic>>> startLive({
    required String title,
    required String describtion,
    required int featurePlanId,
  }) async {
    return await liveSellerRepoImpl.startLive(
      describtion: describtion,
      featurePlanId: featurePlanId,
      title: title,
    );
  }

  Future<ApiResult<Map<String, dynamic>>> getToken({
    required String channleName,
  }) async {
    return await liveSellerRepoImpl.getToken(channleName: channleName);
  }

  Future<ApiResult<Map<String, dynamic>>> endLive({required int id}) async {
    return await liveSellerRepoImpl.endLive(id: id);
  }

  Future<ApiResult<LiveResponse>> getMyLives({
    required Map<String, dynamic> query,
  }) async {
    return await liveSellerRepoImpl.getMyLives(query: query);
  }
}
