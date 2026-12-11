// To parse this JSON data, do
//
//     final liveResponse = liveResponseFromJson(jsonString);

import 'dart:convert';

import 'package:camel_market/util/live_time_helper.dart';

LiveResponse liveResponseFromJson(String str) =>
    LiveResponse.fromJson(json.decode(str));

String liveResponseToJson(LiveResponse data) => json.encode(data.toJson());

class LiveResponse {
  Data? data;
  bool? success;
  dynamic message;
  int? statusCode;
  dynamic errors;

  LiveResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory LiveResponse.fromJson(Map<String, dynamic> json) => LiveResponse(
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
  List<LiveResponseItem>? items;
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
            : List<LiveResponseItem>.from(
              json["items"]!.map((x) => LiveResponseItem.fromJson(x)),
            ),
    totalCount: _toInt(json["totalCount"]),
    pageNumber: _toInt(json["pageNumber"]),
    pageSize: _toInt(json["pageSize"]),
    totalPages: _toInt(json["totalPages"]),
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

class LiveResponseItem {
  int? id;
  String? channelName;
  bool? isActive;
  DateTime? startedAt;

  /// End time sent by the server, if any.
  DateTime? endsAt;
  String? liveName;
  String? liveDescription;
  dynamic sellerName;

  LiveResponseItem({
    this.id,
    this.channelName,
    this.isActive,
    this.startedAt,
    this.endsAt,
    this.liveName,
    this.liveDescription,
    this.sellerName,
  });

  factory LiveResponseItem.fromJson(Map<String, dynamic> json) =>
      LiveResponseItem(
        id: _toInt(json["id"] ?? json["live_Id"] ?? json["liveId"]),
        channelName: json["channel_Name"] ?? json["channelName"],
        isActive: _toBool(json["is_Active"] ?? json["isActive"]),
        startedAt:
            (json["started_At"] ?? json["startedAt"]) == null
                ? null
                : DateTime.tryParse(
                  (json["started_At"] ?? json["startedAt"]).toString(),
                ),
        endsAt: parseLiveEndTime(json),
        liveName: json["live_Name"] ?? json["liveName"] ?? json["title"],
        liveDescription:
            json["live_Description"] ??
            json["liveDescription"] ??
            json["description"],
        sellerName: json["seller_Name"] ?? json["sellerName"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "channel_Name": channelName,
    "is_Active": isActive,
    "started_At": startedAt?.toIso8601String(),
    "end_Time": endsAt?.toUtc().toIso8601String(),
    "live_Name": liveName,
    "live_Description": liveDescription,
    "seller_Name": sellerName,
  };
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

bool? _toBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  final text = value.toString().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}
