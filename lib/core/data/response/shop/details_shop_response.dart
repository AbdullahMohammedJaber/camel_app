import 'dart:convert';

ShopDetailsResponse shopDetailsResponseFromJson(String str) =>
    ShopDetailsResponse.fromJson(json.decode(str));

String shopDetailsResponseToJson(ShopDetailsResponse data) =>
    json.encode(data.toJson());

class ShopDetailsResponse {
  ShopDetailsData? data;
  bool? success;
  dynamic message;
  int? statusCode;
  dynamic errors;

  ShopDetailsResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory ShopDetailsResponse.fromJson(Map<String, dynamic> json) {
    return ShopDetailsResponse(
      data:
          json["data"] == null ? null : ShopDetailsData.fromJson(json["data"]),
      success: json["success"],
      message: json["message"],
      statusCode: json["statusCode"],
      errors: json["errors"],
    );
  }

  Map<String, dynamic> toJson() => {
    "data": data?.toJson(),
    "success": success,
    "message": message,
    "statusCode": statusCode,
    "errors": errors,
  };
}

class ShopDetailsData {
  int? profileId;
  String? storeName;
  String? storeAddress;
  String? storeCity;
  String? whatsappNumber;
  String? storeMap;
  String? description;
  String? logo;
  String? coverImage;

  bool? liveStreamEnabled;
  bool? auctionEnabled;

  DateTime? joiningDate;
  DateTime? createdAt;
  String? status;
  int? accountStatus;
  bool? isVerifiedByAdmin;
  String? sellerType;
  int? type;

  String? userId;
  String? fullName;
  String? phone;
  bool? isActive;
  String? image;

  int? openAuctions;
  int? closedAuctions;
  int? activeLiveStreams;
  int? endedLiveStreams;
  int? productsCount;
  int? allAuctions;
  int? allLives;
  int? totalAuctions;
  int? totalLives;
  num? review;
  num? walletBalance;
  int? seller_Id;

  ShopDetailsData({
    this.profileId,
    this.storeName,
    this.seller_Id,
    this.storeAddress,
    this.storeCity,
    this.whatsappNumber,
    this.storeMap,
    this.description,
    this.logo,
    this.coverImage,
    this.liveStreamEnabled,
    this.auctionEnabled,
    this.joiningDate,
    this.createdAt,
    this.status,
    this.accountStatus,
    this.isVerifiedByAdmin,
    this.sellerType,
    this.type,
    this.userId,
    this.fullName,
    this.phone,
    this.isActive,
    this.image,
    this.openAuctions,
    this.closedAuctions,
    this.activeLiveStreams,
    this.endedLiveStreams,
    this.productsCount,
    this.allAuctions,
    this.allLives,
    this.totalAuctions,
    this.totalLives,
    this.review,
    this.walletBalance,
  });

  factory ShopDetailsData.fromJson(Map<String, dynamic> json) {
    return ShopDetailsData(
      profileId: _toInt(json["profileId"]),
      seller_Id: _toInt(json["seller_Id"] ?? json["profileId"]),
      storeName: _value(json["store_Name"] ?? json["storeName"]),
      storeAddress: _value(json["store_Address"] ?? json["address"]),
      storeCity: _value(json["store_City"] ?? json["city"]),
      whatsappNumber: _value(json["whatsapp_Number"] ?? json["whatsappNumber"]),
      storeMap: _value(json["store_Map"] ?? json["mapLocation"]),
      description: _value(json["description"]),
      logo: _value(json["logo"]),
      coverImage: _value(json["coverImage"]),
      liveStreamEnabled:
          json["liveStream_Enabled"] ?? json["liveStreamEnabled"],
      auctionEnabled: json["auction_Enabled"] ?? json["auctionEnabled"],
      joiningDate: _parseServerDate(json["joining_date"] ?? json["createdAt"]),
      createdAt: _parseServerDate(json["createdAt"]),
      status: _value(json["status"] ?? json["accountStatus"]),
      accountStatus: _toInt(json["accountStatus"]),
      isVerifiedByAdmin: json["is_Verified_By_Admin"],
      sellerType: _value(json["sellerType"]),
      type: _toInt(json["type"]),
      userId: _value(json["user_Id"] ?? json["userId"]),
      fullName: _value(json["full_Name"] ?? json["fullName"]),
      phone: _value(json["phone"] ?? json["phoneNumber"]),
      isActive: json["isActive"],
      image: _value(json["image"] ?? json["logo"]),
      openAuctions: _toInt(json["openAuctions"] ?? json["activeAuctions"]),
      closedAuctions: _toInt(json["closedAuctions"]),
      activeLiveStreams: _toInt(
        json["activeLiveStreams"] ?? json["activeLiveStreams"],
      ),
      endedLiveStreams: _toInt(json["endedLiveStreams"]),
      productsCount: _toInt(json["products_Count"] ?? json["productsCount"]),
      allAuctions: _toInt(json["allAuctions"] ?? json["totalAuctions"]),
      allLives: _toInt(json["allLives"] ?? json["totalLives"]),
      totalAuctions: _toInt(json["totalAuctions"] ?? json["allAuctions"]),
      totalLives: _toInt(json["totalLives"] ?? json["allLives"]),
      review: _toNum(json["review"]),
      walletBalance: _toNum(json["walletBalance"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "profileId": profileId,
    "store_Name": storeName,
    "storeName": storeName,
    "seller_Id": seller_Id,
    "store_Address": storeAddress,
    "address": storeAddress,
    "store_City": storeCity,
    "city": storeCity,
    "whatsapp_Number": whatsappNumber,
    "whatsappNumber": whatsappNumber,
    "store_Map": storeMap,
    "mapLocation": storeMap,
    "description": description,
    "logo": logo,
    "coverImage": coverImage,
    "liveStream_Enabled": liveStreamEnabled,
    "liveStreamEnabled": liveStreamEnabled,
    "auction_Enabled": auctionEnabled,
    "auctionEnabled": auctionEnabled,
    "joining_date": joiningDate?.toUtc().toIso8601String(),
    "createdAt": createdAt?.toUtc().toIso8601String(),
    "status": status,
    "accountStatus": accountStatus,
    "is_Verified_By_Admin": isVerifiedByAdmin,
    "sellerType": sellerType,
    "type": type,
    "user_Id": userId,
    "userId": userId,
    "full_Name": fullName,
    "fullName": fullName,
    "phone": phone,
    "phoneNumber": phone,
    "isActive": isActive,
    "image": image,
    "openAuctions": openAuctions,
    "activeAuctions": openAuctions,
    "closedAuctions": closedAuctions,
    "activeLiveStreams": activeLiveStreams,
    "endedLiveStreams": endedLiveStreams,
    "products_Count": productsCount,
    "productsCount": productsCount,
    "allAuctions": allAuctions,
    "allLives": allLives,
    "totalAuctions": totalAuctions,
    "totalLives": totalLives,
    "review": review,
    "walletBalance": walletBalance,
  };

  /// The backend sometimes puts the owner's phone number in storeName, so a
  /// phone-like storeName is never shown as the name.
  bool get _storeNameIsPhone =>
      storeName != null && RegExp(r'^\+?[\d\s-]{6,}$').hasMatch(storeName!);

  /// Name to show for the store: fullName first, then a real storeName.
  String? get displayName =>
      fullName ?? (_storeNameIsPhone ? null : storeName);

  /// Phone to show. Never taken from a phone-like storeName: the backend
  /// sends phoneNumber null on purpose to guests and to users from another
  /// country.
  String? get displayPhone => phone;

  static DateTime? _parseServerDate(dynamic rawDate) {
    if (rawDate == null) return null;

    final value = rawDate.toString();
    final normalized = value.endsWith('Z') ? value : '${value}Z';

    return DateTime.tryParse(normalized)?.toLocal();
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static num? _toNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    return num.tryParse(value.toString());
  }

  static String? _value(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text.toLowerCase() == 'null') {
      return null;
    }
    return text;
  }
}
