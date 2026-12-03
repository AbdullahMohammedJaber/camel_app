import 'package:camel_market/core/data/response/category/breeds_response.dart';
import 'package:camel_market/core/data/response/category/category_response.dart';
import 'package:camel_market/core/domain/repo/category/category_repo.dart';
import 'package:camel_market/core/server/result.dart';

class CategoryUsecase {
  CategoryRepoImpl categoryRepoImpl;
  CategoryUsecase(this.categoryRepoImpl);

  Future<ApiResult<CategoryResponse>> getCategory({required int page}) async {
    return await categoryRepoImpl.getCategory(page: page);
  }

  Future<ApiResult<CategoryResponse>> getAdvertiserCategories({
    required int page,
  }) async {
    return await categoryRepoImpl.getAdvertiserCategories(page: page);
  }

  Future<ApiResult<CategoryResponse>> getOpeningClosingCategories({
    required bool hasActivePackage,
    required int page,
  }) async {
    return await categoryRepoImpl.getOpeningClosingCategories(
      hasActivePackage: hasActivePackage,
      page: page,
    );
  }

  Future<ApiResult<BreedsResponse>> getBreeds({required int page}) async {
    return await categoryRepoImpl.getBreeds(page: page);
  }
}
