import 'package:camel_market/util/constants/app_strings.dart';

class FeaturePlanResponse {
  final List<FeaturePlan> data;
  final bool? success;
  final dynamic message;
  final int? statusCode;
  final dynamic errors;

  const FeaturePlanResponse({
    required this.data,
    this.success,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory FeaturePlanResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return FeaturePlanResponse(
      data:
          rawData is List
              ? rawData
                  .whereType<Map>()
                  .map(
                    (item) =>
                        FeaturePlan.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
              : const [],
      success: json['success'],
      message: json['message'],
      statusCode: json['statusCode'],
      errors: json['errors'],
    );
  }
}

class FeaturePlan {
  final int? id;
  final String? featureName;
  final String? name;
  final num? price;
  final int? durationValue;
  final int? durationType;
  final int? quantityLimit;
  final bool isLifetime;
  final bool isActive;

  const FeaturePlan({
    this.id,
    this.featureName,
    this.name,
    this.price,
    this.durationValue,
    this.durationType,
    this.quantityLimit,
    this.isLifetime = false,
    this.isActive = false,
  });

  factory FeaturePlan.fromJson(Map<String, dynamic> json) {
    return FeaturePlan(
      id: _toInt(json['id']),
      featureName: json['featureName']?.toString(),
      name: json['name']?.toString(),
      price: _toNum(json['price']),
      durationValue: _toInt(json['duration_Value']),
      durationType: _toInt(json['duration_Type']),
      quantityLimit: _toInt(json['quantity_Limit']),
      isLifetime: json['is_Lifetime'] == true,
      isActive: json['isActive'] == true,
    );
  }

  String get title => name?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';

  String get priceText {
    if (price == null) return AppStrings.dAs2;
    final value =
        price! % 1 == 0 ? price!.toInt().toString() : price!.toStringAsFixed(2);
    return AppStrings.kwdAmount(value);
  }

  String get durationText {
    if (isLifetime) return AppStrings.lifetime;

    final value = durationValue ?? 1;
    switch (durationType) {
      case 2:
        return value == 1 ? AppStrings.day : AppStrings.daysCount(value);
      case 3:
        return value == 1 ? AppStrings.week : AppStrings.weeksCount(value);
      case 4:
        return value == 1 ? AppStrings.month : AppStrings.monthsCount(value);
      default:
        return title.isNotEmpty ? title : '$value';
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
}
