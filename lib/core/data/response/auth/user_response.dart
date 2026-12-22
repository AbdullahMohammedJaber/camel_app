// To parse this JSON data, do
//
//     final userResponse = userResponseFromJson(jsonString);

import 'dart:convert';

UserResponse userResponseFromJson(String str) =>
    UserResponse.fromJson(json.decode(str));

String userResponseToJson(UserResponse data) => json.encode(data.toJson());

enum UserVerificationStatus {
  pending(1),
  active(2),
  rejected(3),
  needModification(4),
  unknown(null);

  final int? value;
  const UserVerificationStatus(this.value);

  static UserVerificationStatus fromValue(int? value) {
    switch (value) {
      case 1:
        return UserVerificationStatus.pending;
      case 2:
        return UserVerificationStatus.active;
      case 3:
        return UserVerificationStatus.rejected;
      case 4:
        return UserVerificationStatus.needModification;
      default:
        return UserVerificationStatus.unknown;
    }
  }
}

class UserResponse {
  Data? data;
  bool? success;
  dynamic message;
  int? statusCode;
  dynamic errors;

  UserResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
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
  String? accessToken;
  String? refreshToken;
  String? phone;
  String? fullname;
  String? profileImage;
  int? status;
  bool? isverify;
  String? userId;
  String? role;
  bool? hasBusinessProfile;
  bool? hasActiveSubscription;
  int? verificationStatus;
  bool? canEditVerification;
  String? verificationRejectionReason;

  /// The user's country, fixed at signup. Null for sessions from before
  /// multi-country support until their first token refresh.
  int? countryId;

  Data({
    this.accessToken,
    this.refreshToken,
    this.phone,
    this.fullname,
    this.profileImage,
    this.status,
    this.isverify,
    this.userId,
    this.role,
    this.hasBusinessProfile,
    this.hasActiveSubscription,
    this.verificationStatus,
    this.canEditVerification,
    this.verificationRejectionReason,
    this.countryId,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    accessToken: json["accessToken"],
    refreshToken: json["refreshToken"],
    phone: json["phone"],
    fullname: json["fullName"] ?? json["fullname"],
    profileImage: json["profileImage"],
    status: json["status"],
    isverify:
        _readInt(json["verificationStatus"] ?? json["verification_Status"]) !=
                null
            ? _readInt(
                  json["verificationStatus"] ?? json["verification_Status"],
                ) ==
                UserVerificationStatus.active.value
            : json["isverify"] ?? json["isVerify"],
    userId: json["userId"]?.toString(),
    role: json["role"],
    hasBusinessProfile: json["hasBusinessProfile"],
    hasActiveSubscription: json["hasActiveSubscription"],
    verificationStatus: _readInt(
      json["verificationStatus"] ?? json["verification_Status"],
    ),
    canEditVerification: json["canEditVerification"],
    verificationRejectionReason:
        json["verificationRejectionReason"]?.toString() ??
        json["verificationRejectReason"]?.toString() ??
        json["rejectionReason"]?.toString() ??
        json["rejection_Reason"]?.toString() ??
        json["rejectReason"]?.toString() ??
        json["reject_Reason"]?.toString() ??
        json["reason"]?.toString(),
    countryId: _readInt(json["countryId"] ?? json["country_Id"]),
  );

  UserVerificationStatus get verificationState =>
      UserVerificationStatus.fromValue(verificationStatus);

  bool get isVerificationPending =>
      verificationState == UserVerificationStatus.pending;

  bool get isVerificationActive =>
      verificationState == UserVerificationStatus.active ||
      (verificationState == UserVerificationStatus.unknown && isverify == true);

  bool get isVerificationRejected =>
      verificationState == UserVerificationStatus.rejected;

  bool get isVerificationNeedModification =>
      verificationState == UserVerificationStatus.needModification;

  Map<String, dynamic> toJson() => {
    "accessToken": accessToken,
    "refreshToken": refreshToken,
    "phone": phone,
    "fullName": fullname,
    "fullname": fullname,
    "profileImage": profileImage,
    "status": status,
    "isverify": isverify,
    "userId": userId,
    "role": role,
    "hasBusinessProfile": hasBusinessProfile,
    "hasActiveSubscription": hasActiveSubscription,
    "verificationStatus": verificationStatus,
    "canEditVerification": canEditVerification,
    "verificationRejectionReason": verificationRejectionReason,
    "rejectReason": verificationRejectionReason,
    "countryId": countryId,
  };

  static int? _readInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
