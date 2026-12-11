// To parse this JSON data, do
//
//     final categoryResponse = categoryResponseFromJson(jsonString);

import 'dart:convert';

CategoryResponse categoryResponseFromJson(String str) =>
    CategoryResponse.fromJson(json.decode(str));

String categoryResponseToJson(CategoryResponse data) =>
    json.encode(data.toJson());

class CategoryResponse {
  Data? data;
  bool? success;
  dynamic message;
  int? statusCode;
  dynamic errors;

  CategoryResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) =>
      CategoryResponse(
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        success: json["success"],
        message: json["message"],
        statusCode: json["statusCode"],
        errors: json["errors"],
      );

  Map<String, dynamic> toJson() => {
    "data": data?.toJson(),
    "success": success,
    "message": message,
    "statusCode": statusCode,
    "errors": errors,
  };
}

class Data {
  List<Category>? items;
  int? totalCount;
  int? pageNumber;
  int? pageSize;
  int? totalPages;

  Data({
    this.items,
    this.totalCount,
    this.pageNumber,
    this.pageSize,
    this.totalPages,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    items:
        json["items"] == null
            ? []
            : List<Category>.from(
              json["items"]!.map((x) => Category.fromJson(x)),
            ),
    totalCount: json["totalCount"],
    pageNumber: json["pageNumber"],
    pageSize: json["pageSize"],
    totalPages: json["totalPages"],
  );

  Map<String, dynamic> toJson() => {
    "items":
        items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
    "totalCount": totalCount,
    "pageNumber": pageNumber,
    "pageSize": pageSize,
    "totalPages": totalPages,
  };
}

class Category {
  int? id;
  String? categoryName;
  int? categoryType;
  String? description;
  int? productNumber;
  bool? hasActivePackage;
  DateTime? packageEndDate;
  int? remainingProducts;
  int? planId;

  /// The category's icon (a full URL or an /img/ file name), shown inside the
  /// circle in the category picker. Null when the server sends none.
  String? image;

  Category({
    this.id,
    this.categoryName,
    this.categoryType,
    this.description,
    this.productNumber,
    this.hasActivePackage,
    this.packageEndDate,
    this.remainingProducts,
    this.planId,
    this.image,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json["id"],
    categoryName: json["category_Name"],
    categoryType: json["category_Type"],
    description: json["description"],
    productNumber: json["product_Number"],
    hasActivePackage: json["hasActivePackage"],
    packageEndDate:
        json["packageEndDate"] == null
            ? null
            : DateTime.tryParse(json["packageEndDate"].toString()),
    remainingProducts: json["remainingProducts"],
    planId: json["planId"],
    image: _readImage(json),
  );

  /// The image key isn't fixed across the backend, so read the usual names.
  static String? _readImage(Map<String, dynamic> json) {
    const keys = [
      'image', 'imageUrl', 'image_Url', 'imagePath', 'image_Path', 'icon',
      'iconUrl', 'icon_Url', 'categoryImage', 'category_Image', 'img',
    ];
    for (final key in keys) {
      final value = json[key]?.toString().trim() ?? '';
      if (value.isNotEmpty && value != 'null') return value;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "category_Name": categoryName,
    "category_Type": categoryType,
    "description": description,
    "product_Number": productNumber,
    "hasActivePackage": hasActivePackage,
    "packageEndDate": packageEndDate?.toIso8601String(),
    "remainingProducts": remainingProducts,
    "planId": planId,
    "image": image,
  };
}
