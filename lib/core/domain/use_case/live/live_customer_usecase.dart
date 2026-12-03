import 'package:camel_market/core/data/response/live/all_live_response.dart';
import 'package:camel_market/core/domain/repo/live/live_customer_repo.dart';
import 'package:camel_market/core/server/result.dart';

class LiveCustomerUsecase {
  LiveCustomerRepoImpl liveCustomerRepoImpl;
  LiveCustomerUsecase(this.liveCustomerRepoImpl);
  Future<ApiResult<LiveResponse>> getAllLive({
    required Map<String, dynamic> query,
  }) async {
    return await liveCustomerRepoImpl.getAllLive(query: query);
  }
}
