import 'package:camel_market/core/data/response/auth/current_subscription_response.dart';
import 'package:camel_market/util/constants/app_strings.dart';

class SubscriptionPlanResponse {
  final SubscriptionPlan? data;
  final bool? success;
  final dynamic message;
  final int? statusCode;

  const SubscriptionPlanResponse({
    this.data,
    this.success,
    this.message,
    this.statusCode,
  });

  factory SubscriptionPlanResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return SubscriptionPlanResponse(
      data:
          rawData is Map<String, dynamic>
              ? SubscriptionPlan.fromJson(rawData)
              : SubscriptionPlan.fromJson(json),
      success: json['success'],
      message: json['message'],
      statusCode: json['statusCode'],
    );
  }
}

class SubscriptionPlan {
  final dynamic id;
  final String title;
  final String? description;
  final num? price;
  final String? currency;
  final String? period;

  const SubscriptionPlan({
    this.id,
    required this.title,
    this.description,
    this.price,
    this.currency,
    this.period,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] ?? json['planId'] ?? json['subscriptionPlanId'],
      title:
          _firstString(json, [
            'title',
            'name',
            'planName',
            'subscriptionName',
            'type',
          ]) ??
          AppStrings.planAlashtrak,
      description: _firstString(json, ['description', 'details', 'note']),
      price: _firstNumber(json, ['price', 'amount', 'cost', 'total']),
      currency: _firstString(json, ['currency', 'currencyCode']) ?? 'KWD',
      period: _firstString(json, ['period', 'duration', 'interval']),
    );
  }

  /// Plan shown on the payment screen for an existing (pending) subscription
  /// returned by Subscription/GetCurrentSubscription.
  factory SubscriptionPlan.fromCurrentSubscription(
    CurrentSubscription current, {
    SubscriptionPlan? fallback,
  }) {
    return SubscriptionPlan(
      id: fallback?.id,
      title:
          current.planName?.isNotEmpty == true
              ? current.planName!
              : fallback?.title ?? AppStrings.planAlashtrak,
      description: fallback?.description,
      price: current.amount ?? fallback?.price,
      currency: fallback?.currency ?? 'KWD',
      period: fallback?.period,
    );
  }

  /// Parses plans from a payload where `data` is a list, an object holding a
  /// list (`plans` / `items`), or a single plan object.
  static List<SubscriptionPlan> listFromPayload(Map<String, dynamic> payload) {
    final data = payload['data'];
    List<dynamic>? rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      final nested = data['plans'] ?? data['items'] ?? data['data'];
      if (nested is List) {
        rawList = nested;
      } else {
        return [SubscriptionPlan.fromJson(Map<String, dynamic>.from(data))];
      }
    }
    if (rawList == null) return const [];
    return rawList
        .whereType<Map>()
        .map((e) => SubscriptionPlan.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  String get priceText {
    if (price == null) return '';
    final value =
        price! % 1 == 0 ? price!.toInt().toString() : price.toString();
    final suffix = period == null || period!.isEmpty ? '' : ' / $period';
    return '$value $currency$suffix';
  }

  static String? _firstString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return null;
  }

  static num? _firstNumber(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value;
      if (value is String) return num.tryParse(value);
    }
    return null;
  }
}
