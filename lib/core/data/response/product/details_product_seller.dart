// To parse this JSON data, do
//
//     final detailsProductSellerResponse = detailsProductSellerResponseFromJson(jsonString);

import 'dart:convert';

DetailsProductSellerResponse detailsProductSellerResponseFromJson(String str) =>
    DetailsProductSellerResponse.fromJson(json.decode(str));

String detailsProductSellerResponseToJson(DetailsProductSellerResponse data) =>
    json.encode(data.toJson());

class DetailsProductSellerResponse {
  Data? data;
  bool? success;
  dynamic message;
  num? statusCode;
  dynamic errors;

  DetailsProductSellerResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory DetailsProductSellerResponse.fromJson(Map<String, dynamic> json) =>
      DetailsProductSellerResponse(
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
  num? id;
  String? name;
  String? description;
  num? fixedPrice;
  dynamic sellerId;
  dynamic sellerName;
  num? status;
  num? categoryId;
  String? categoryName;
  num? wight;
  num? age;
  String? address;
  num? breedId;
  String? breedName;
  bool? isAuctioned;
  List<ImageProduct>? images;
  List<dynamic>? auctions;
  DateTime? createdAt;
  String? adsNumber;
  String? userId;
  String? userName;
  String? phoneNumber;
  num? ownerType;
  String? businessName;
  String? businessLogo;
  num? businessType;
  String? businessAddress;
  String? businessCity;
  String? businessWhatsapp;
  num? featurePlanId;
  String? featurePlanName;
  DateTime? adStartDate;
  DateTime? adEndDate;

  Data({
    this.id,
    this.name,
    this.description,
    this.fixedPrice,
    this.userId,
    this.userName,
    this.sellerId,
    this.sellerName,
    this.status,
    this.categoryId,
    this.categoryName,
    this.wight,
    this.age,
    this.address,
    this.breedId,
    this.breedName,
    this.isAuctioned,
    this.images,
    this.auctions,
    this.createdAt,
    this.adsNumber,
    this.phoneNumber,
    this.ownerType,
    this.businessName,
    this.businessLogo,
    this.businessType,
    this.businessAddress,
    this.businessCity,
    this.businessWhatsapp,
    this.featurePlanId,
    this.featurePlanName,
    this.adStartDate,
    this.adEndDate,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    userId: _value(json["owner_Id"] ?? json["user_Id"] ?? json["userId"]),
    userName: _value(json["user_Name"] ?? json["userName"]),
    name: json["name"],
    description: json["description"],
    fixedPrice: json["fixed_Price"],
    sellerId: json["seller_Id"] ?? json["owner_Id"],
    sellerName:
        json["seller_Name"] ?? json["business_Name"] ?? json["user_Name"],
    status: json["status"],
    categoryId: json["category_Id"],
    categoryName: json["category_Name"],
    wight: json["wight"],
    age: json["age"],
    address: json["address"],
    breedId: json["breed_Id"],
    breedName: json["breed_Name"],
    isAuctioned: json["is_Auctioned"],
    createdAt:
        json["created_At"] == null ? null : DateTime.parse(json["created_At"]),
    adsNumber: json["ads_Number"],
    phoneNumber: _value(json["phone_Number"]),
    ownerType: json["ownerType"],
    businessName: _value(json["business_Name"]),
    businessLogo: _value(json["business_Logo"]),
    businessType: json["business_Type"],
    businessAddress: _value(json["business_Address"]),
    businessCity: _value(json["business_City"]),
    businessWhatsapp: _value(json["business_Whatsapp"]),
    featurePlanId: json["featurePlan_Id"],
    featurePlanName: _value(json["featurePlan_Name"]),
    adStartDate:
        json["ad_Start_Date"] == null
            ? null
            : DateTime.parse(json["ad_Start_Date"]),
    adEndDate:
        json["ad_End_Date"] == null
            ? null
            : DateTime.parse(json["ad_End_Date"]),
    images:
        json["images"] == null
            ? []
            : List<ImageProduct>.from(
              json["images"]!.map((x) => ImageProduct.fromJson(x)),
            ),
    auctions:
        json["auctions"] == null
            ? []
            : List<dynamic>.from(json["auctions"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "fixed_Price": fixedPrice,
    "seller_Id": sellerId,
    "seller_Name": sellerName,
    "status": status,
    "category_Id": categoryId,
    "category_Name": categoryName,
    "wight": wight,
    "age": age,
    "address": address,
    "breed_Id": breedId,
    "breed_Name": breedName,
    "is_Auctioned": isAuctioned,
    "created_At": createdAt?.toIso8601String(),
    "ads_Number": adsNumber,
    "images":
        images == null
            ? []
            : List<dynamic>.from(images!.map((x) => x.toJson())),
    "auctions":
        auctions == null ? [] : List<dynamic>.from(auctions!.map((x) => x)),
    "owner_Id": userId,
    "user_Name": userName,
    "phone_Number": phoneNumber,
    "ownerType": ownerType,
    "business_Name": businessName,
    "business_Logo": businessLogo,
    "business_Type": businessType,
    "business_Address": businessAddress,
    "business_City": businessCity,
    "business_Whatsapp": businessWhatsapp,
    "featurePlan_Id": featurePlanId,
    "featurePlan_Name": featurePlanName,
    "ad_Start_Date": adStartDate?.toIso8601String(),
    "ad_End_Date": adEndDate?.toIso8601String(),
  };

  String? get chatSellerId => userId ?? _value(sellerId);
}

String? _value(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

class ImageProduct {
  num? id;
  String? imageName;
  bool? isPrimary;

  ImageProduct({this.id, this.imageName, this.isPrimary});

  factory ImageProduct.fromJson(Map<String, dynamic> json) => ImageProduct(
    id: json["id"],
    imageName: json["image_Name"],
    isPrimary: json["is_Primary"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "image_Name": imageName,
    "is_Primary": isPrimary,
  };
}
