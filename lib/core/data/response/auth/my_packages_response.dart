/// Response of `ProductPackages/GetMyPackages`.
class MyPackagesResponse {
  final List<MyPackage> data;
  final bool? success;
  final dynamic message;
  final int? statusCode;
  final dynamic errors;

  const MyPackagesResponse({
    required this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory MyPackagesResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return MyPackagesResponse(
      data:
          rawData is List
              ? rawData
                  .whereType<Map>()
                  .map((item) => MyPackage.fromJson(Map<String, dynamic>.from(item)))
                  .toList()
              : const [],
      success: json['success'],
      message: json['message'],
      statusCode: _toInt(json['statusCode']),
      errors: json['errors'],
    );
  }
}

class MyPackage {
  /// `status` value the backend sends for an active package.
  static const int activeStatus = 1;

  final int? id;
  final int? categoryId;
  final String? categoryName;
  final int? planId;
  final String? planName;
  final int? quantity;
  final int? usedCount;
  final int? remaining;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? status;

  const MyPackage({
    this.id,
    this.categoryId,
    this.categoryName,
    this.planId,
    this.planName,
    this.quantity,
    this.usedCount,
    this.remaining,
    this.startDate,
    this.endDate,
    this.status,
  });

  factory MyPackage.fromJson(Map<String, dynamic> json) {
    return MyPackage(
      id: _toInt(json['id']),
      categoryId: _toInt(json['category_Id']),
      categoryName: _toText(json['category_Name']),
      planId: _toInt(json['plan_Id']),
      planName: _toText(json['plan_Name']),
      quantity: _toInt(json['quantity']),
      usedCount: _toInt(json['usedCount']),
      remaining: _toInt(json['remaining']),
      startDate: _toDate(json['startDate']),
      endDate: _toDate(json['endDate']),
      status: _toInt(json['status']),
    );
  }

  /// Active when the backend marks it active and the end date hasn't passed.
  bool get isActive {
    if (status != activeStatus) return false;
    return endDate == null || endDate!.isAfter(DateTime.now());
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _toText(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text.replaceAll(RegExp(r'\s+'), ' ');
}

DateTime? _toDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
