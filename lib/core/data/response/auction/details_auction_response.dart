// To parse this JSON data, do
//
//     final detailsAuctionsResponse = detailsAuctionsResponseFromJson(jsonString);

import 'dart:convert';

import 'package:camel_market/util/auction_status_helper.dart';

DetailsAuctionsResponse detailsAuctionsResponseFromJson(String str) =>
    DetailsAuctionsResponse.fromJson(json.decode(str));

String detailsAuctionsResponseToJson(DetailsAuctionsResponse data) =>
    json.encode(data.toJson());

class DetailsAuctionsResponse {
  AuctionDetails? data;
  bool? success;
  dynamic message;
  num? statusCode;
  dynamic errors;

  DetailsAuctionsResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory DetailsAuctionsResponse.fromJson(Map<String, dynamic> json) =>
      DetailsAuctionsResponse(
        data:
            json["data"] == null ? null : AuctionDetails.fromJson(json["data"]),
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

class AuctionDetails {
  num? id;
  String? title;
  String? description;
  dynamic address;
  num? currentPrice;
  num? startPrice;
  DateTime? startTime;
  DateTime? endTime;
  num? status;
  List<AuctionBid>? bids;
  List<ImageAuction>? images;
  dynamic sellerId;
  String? sellerName;
  String? sellerPhoneNumber;
  String? userId;
  String? userName;

  AuctionDetails({
    this.id,
    this.title,
    this.userId,
    this.userName,
    this.description,
    this.address,
    this.currentPrice,
    this.startPrice,
    this.startTime,
    this.endTime,
    this.status,
    this.bids,
    this.images,
    this.sellerId,
    this.sellerName,
    this.sellerPhoneNumber,
  });

  factory AuctionDetails.fromJson(Map<String, dynamic> json) => AuctionDetails(
    id: json["id"],
    sellerId: json["seller_Id"] ?? json["sellerId"],
    sellerName: _value(json["seller_Name"] ?? json["sellerName"]),
    sellerPhoneNumber: _value(
      json["seller_Phone_Number"] ?? json["sellerPhoneNumber"],
    ),
    userId: _value(json["user_Id"] ?? json["userId"]),
    userName: _value(json["user_Name"] ?? json["userName"]),
    startPrice: _toNum(json["start_Price"] ?? json["startPrice"]),
    title: _value(json["title"]),
    description: _value(json["description"]),
    address: json["address"],
    currentPrice: _toNum(json["current_Price"] ?? json["currentPrice"]),
    startTime: parseAuctionDate(json["start_Time"]),
    endTime: parseAuctionDate(json["end_Time"]),
    status: _toNum(json["status"]),
    bids:
        json["bids"] == null
            ? []
            : List<AuctionBid>.from(
              json["bids"]!.map((x) => AuctionBid.fromJson(x)),
            ),
    images:
        json["images"] == null
            ? []
            : List<ImageAuction>.from(
              json["images"]!.map((x) => ImageAuction.fromJson(x)),
            ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "start_Price": startPrice,
    "title": title,
    "user_Id": userId,
    "user_Name": userName,
    "description": description,
    "address": address,
    "current_Price": currentPrice,
    "start_Time": startTime?.toIso8601String(),
    "end_Time": endTime?.toIso8601String(),
    "status": status,
    "seller_Id": sellerId,
    "seller_Name": sellerName,
    "seller_Phone_Number": sellerPhoneNumber,

    "bids":
        bids == null ? [] : List<dynamic>.from(bids!.map((x) => x.toJson())),
    "images":
        images == null
            ? []
            : List<dynamic>.from(images!.map((x) => x.toJson())),
  };

  String? get chatSellerId => userId;
}

class AuctionBid {
  num? amount;
  DateTime? createdAt;
  String? customerId;
  String? customerName;

  AuctionBid({this.amount, this.createdAt, this.customerId, this.customerName});

  factory AuctionBid.fromJson(Map<String, dynamic> json) {
    final rawDate = json["created_At"];

    DateTime? parsedDate;

    if (rawDate != null) {
      final normalized =
          rawDate.toString().endsWith('Z') ? rawDate : '${rawDate}Z';

      parsedDate = DateTime.parse(normalized).toLocal();
    }

    return AuctionBid(
      amount: json["amount"],
      createdAt: parsedDate,
      customerId: json["customer_Id"]?.toString(),
      customerName: json["customer_Name"]?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    "amount": amount,
    "created_At": createdAt?.toUtc().toIso8601String(),
    "customer_Id": customerId,
    "customer_Name": customerName,
  };
}

class ImageAuction {
  num? id;
  String? imageName;

  ImageAuction({this.id, this.imageName});

  factory ImageAuction.fromJson(Map<String, dynamic> json) => ImageAuction(
    id: json["id"],
    imageName: _value(json["image_Name"] ?? json["imageName"]),
  );

  Map<String, dynamic> toJson() => {"id": id, "image_Name": imageName};
}

String? _value(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

num? _toNum(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  return num.tryParse(value.toString());
}
