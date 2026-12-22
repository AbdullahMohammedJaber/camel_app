import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/core/server/servise.dart';

abstract class ProductCustomerDataSource {
  Future<ApiResult<Map<String, dynamic>>> getProducts({
    Map<String, dynamic>? quary,
  });
}

class ProductCustomerDataSourceImpl extends ProductCustomerDataSource {
  DioClient dioClient;
  ProductCustomerDataSourceImpl(this.dioClient);
  @override
  Future<ApiResult<Map<String, dynamic>>> getProducts({
    Map<String, dynamic>? quary,
  }) async {
    return dioClient.request(
      path: ApiService.products,
      method: 'GET',
      queryParameters: CountryService.instance.withBrowsingCountry(quary),
    );
  }
}
