// To parse this JSON data, do
//
//     final dataSellerResponse = dataSellerResponseFromJson(jsonString);

import 'dart:convert';

DataSellerResponse dataSellerResponseFromJson(String str) =>
    DataSellerResponse.fromJson(json.decode(str));

String dataSellerResponseToJson(DataSellerResponse data) =>
    json.encode(data.toJson());

class DataSellerResponse {
  Data? data;
  bool? success;
  dynamic message;
  int? statusCode;
  dynamic errors;

  DataSellerResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory DataSellerResponse.fromJson(Map<String, dynamic> json) =>
      DataSellerResponse(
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
  int? profileId;
  dynamic storeName;
  dynamic storeAddress;
  dynamic storeCity;
  dynamic whatsappNumber;
  dynamic storeMap;
  String? description;
  String? logo;
  String? coverImage;
  int? type;
  bool? liveStreamEnabled;
  bool? auctionEnabled;
  DateTime? joiningDate;
  dynamic status;
  bool? isVerifiedByAdmin;
  String? sellerType;
  String? userId;
  String? fullName;
  String? phone;
  String? email;
  String? profileImage;
  DateTime? createdAt;
  bool? isActive;
  int? openAuctions;
  int? closedAuctions;
  int? activeLiveStreams;
  int? endedLiveStreams;
  int? productsCount;
  num? walletBalance;
  num? points;
  int? activeAdsCount;
  int? expiredAdsCount;
  int? allAuctions;
  int? allLives;

  Data({
    this.profileId,
    this.storeName,
    this.storeAddress,
    this.storeCity,
    this.whatsappNumber,
    this.storeMap,
    this.description,
    this.logo,
    this.coverImage,
    this.type,
    this.liveStreamEnabled,
    this.auctionEnabled,
    this.joiningDate,
    this.status,
    this.isVerifiedByAdmin,
    this.sellerType,
    this.userId,
    this.fullName,
    this.phone,
    this.email,
    this.profileImage,
    this.createdAt,
    this.isActive,
    this.openAuctions,
    this.closedAuctions,
    this.activeLiveStreams,
    this.endedLiveStreams,
    this.productsCount,
    this.walletBalance,
    this.points,
    this.activeAdsCount,
    this.expiredAdsCount,
    this.allAuctions,
    this.allLives,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    profileId: _toInt(json["profileId"]),
    storeName: json["store_Name"] ?? json["storeName"],
    storeAddress: json["store_Address"] ?? json["address"],
    storeCity: json["store_City"] ?? json["city"],
    whatsappNumber: json["whatsapp_Number"] ?? json["whatsappNumber"],
    storeMap: json["store_Map"] ?? json["mapLocation"],
    description: json["description"]?.toString(),
    logo: (json["logo"] ?? json["Logo"])?.toString(),
    coverImage:
        (json["coverImage"] ?? json["cover_Image"] ?? json["CoverImage"])
            ?.toString(),
    type: _toInt(json["type"]),
    liveStreamEnabled: json["liveStream_Enabled"] ?? json["liveStreamEnabled"],
    auctionEnabled: json["auction_Enabled"] ?? json["auctionEnabled"],
    joiningDate:
        (json["joining_date"] ?? json["createdAt"]) == null
            ? null
            : DateTime.tryParse(
              (json["joining_date"] ?? json["createdAt"]).toString(),
            ),
    status: json["status"] ?? json["accountStatus"],
    isVerifiedByAdmin: json["is_Verified_By_Admin"],
    sellerType: json["sellerType"],
    userId: json["user_Id"] ?? json["userId"],
    fullName: json["full_Name"] ?? json["fullName"],
    phone: json["phone"] ?? json["phoneNumber"],
    email: json["email"],
    profileImage: json["profileImage"],
    createdAt: _toDateTime(json["createdAt"]),
    isActive: json["isActive"],
    openAuctions: _toInt(json["openAuctions"] ?? json["activeAuctions"]),
    closedAuctions: _toInt(json["closedAuctions"]),
    activeLiveStreams: _toInt(json["activeLiveStreams"]),
    endedLiveStreams: _toInt(json["endedLiveStreams"]),
    productsCount: _toInt(json["products_Count"] ?? json["productsCount"]),
    walletBalance: _toNum(json["walletBalance"]),
    points: _toNum(
      json["points"] ??
          json["Points"] ??
          json["point"] ??
          json["Point"] ??
          json["pointsBalance"] ??
          json["PointsBalance"] ??
          json["pointBalance"] ??
          json["PointBalance"] ??
          json["totalPoints"] ??
          json["TotalPoints"] ??
          json["walletPoints"] ??
          json["WalletPoints"] ??
          json["userPoints"] ??
          json["UserPoints"],
    ),
    activeAdsCount: _toInt(json["activeAdsCount"]),
    expiredAdsCount: _toInt(json["expiredAdsCount"]),
    allAuctions: _toInt(json["allAuctions"] ?? json["totalAuctions"]),
    allLives: _toInt(json["allLives"] ?? json["totalLives"]),
  );

  Map<String, dynamic> toJson() => {
    "profileId": profileId,
    "store_Name": storeName,
    "store_Address": storeAddress,
    "store_City": storeCity,
    "whatsapp_Number": whatsappNumber,
    "store_Map": storeMap,
    "description": description,
    "logo": logo,
    "coverImage": coverImage,
    "type": type,
    "liveStream_Enabled": liveStreamEnabled,
    "auction_Enabled": auctionEnabled,
    "joining_date": joiningDate?.toIso8601String(),
    "status": status,
    "is_Verified_By_Admin": isVerifiedByAdmin,
    "sellerType": sellerType,
    "user_Id": userId,
    "full_Name": fullName,
    "phone": phone,
    "email": email,
    "profileImage": profileImage,
    "createdAt": createdAt?.toIso8601String(),
    "isActive": isActive,
    "openAuctions": openAuctions,
    "closedAuctions": closedAuctions,
    "activeLiveStreams": activeLiveStreams,
    "endedLiveStreams": endedLiveStreams,
    "products_Count": productsCount,
    "walletBalance": walletBalance,
    "points": points,
    "activeAdsCount": activeAdsCount,
    "expiredAdsCount": expiredAdsCount,
    "allAuctions": allAuctions,
    "allLives": allLives,
  };

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static num? _toNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
