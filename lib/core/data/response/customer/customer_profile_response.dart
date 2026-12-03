class CustomerProfileResponse {
  final CustomerProfileData? data;
  final bool? success;
  final dynamic message;
  final int? statusCode;
  final dynamic errors;

  CustomerProfileResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory CustomerProfileResponse.fromJson(Map<String, dynamic> json) {
    return CustomerProfileResponse(
      data:
          json['data'] == null
              ? null
              : CustomerProfileData.fromJson(
                Map<String, dynamic>.from(json['data']),
              ),
      success: json['success'],
      message: json['message'],
      statusCode: _toInt(json['statusCode']),
      errors: json['errors'],
    );
  }
}

class CustomerProfileData {
  final String? userId;
  final String? fullName;
  final String? phoneNumber;
  final String? profileImage;
  final int? status;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final num? walletBalance;
  final int? auctionsParticipated;
  final int? liveCommentsCount;
  final int? wonAuctionsCount;

  CustomerProfileData({
    this.userId,
    this.fullName,
    this.phoneNumber,
    this.profileImage,
    this.status,
    this.createdAt,
    this.lastLoginAt,
    this.walletBalance,
    this.auctionsParticipated,
    this.liveCommentsCount,
    this.wonAuctionsCount,
  });

  factory CustomerProfileData.fromJson(Map<String, dynamic> json) {
    return CustomerProfileData(
      userId: json['userId']?.toString(),
      fullName: json['fullName']?.toString(),
      phoneNumber: json['phoneNumber']?.toString(),
      profileImage: json['profileImage']?.toString(),
      status: _toInt(json['status']),
      createdAt: _toDateTime(json['createdAt']),
      lastLoginAt: _toDateTime(json['lastLoginAt']),
      walletBalance: _toNum(json['walletBalance']),
      auctionsParticipated: _toInt(json['auctionsParticipated']),
      liveCommentsCount: _toInt(json['liveCommentsCount']),
      wonAuctionsCount: _toInt(json['wonAuctionsCount']),
    );
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

num? _toNum(dynamic value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '');
}

DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}
