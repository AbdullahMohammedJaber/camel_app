import 'package:camel_market/util/constants/app_strings.dart';

class CurrentSubscriptionResponse {
  final CurrentSubscription? data;
  final bool? success;
  final dynamic message;
  final int? statusCode;
  final dynamic errors;

  const CurrentSubscriptionResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory CurrentSubscriptionResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return CurrentSubscriptionResponse(
      data:
          rawData is Map<String, dynamic>
              ? CurrentSubscription.fromJson(rawData)
              : null,
      success: json['success'],
      message: json['message'],
      statusCode: json['statusCode'],
      errors: json['errors'],
    );
  }
}

class CurrentSubscription {
  final int? subscriptionId;
  final int? planId;
  final String? planName;
  final num? amount;
  final int? status;
  final bool? isLifetime;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? remainingDays;

  const CurrentSubscription({
    this.subscriptionId,
    this.planId,
    this.planName,
    this.amount,
    this.status,
    this.isLifetime,
    this.startDate,
    this.endDate,
    this.remainingDays,
  });

  factory CurrentSubscription.fromJson(Map<String, dynamic> json) {
    return CurrentSubscription(
      subscriptionId: _toInt(json['subscriptionId']),
      planId: _toInt(
        json['planId'] ?? json['subscriptionPlanId'] ?? json['plan_Id'],
      ),
      planName: json['planName']?.toString(),
      amount: _toNum(json['amount']),
      status: _toInt(json['status']),
      isLifetime: json['isLifetime'] == true,
      startDate: _toDate(json['startDate']),
      endDate: _toDate(json['endDate']),
      remainingDays: _toInt(json['remainingDays']),
    );
  }

  String get amountText {
    if (amount == null) return AppStrings.dAs2;
    final value =
        amount! % 1 == 0
            ? amount!.toInt().toString()
            : amount!.toStringAsFixed(2);
    return AppStrings.kwdAmount(value);
  }

  String get statusText {
    switch (status) {
      case 1:
        return AppStrings.underAlantzar;
      case 2:
        return AppStrings.active;
      case 3:
        return AppStrings.ended;
      case 4:
        return AppStrings.mlghy;
      default:
        return AppStrings.notMhdd;
    }
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static num? _toNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
