import 'package:camel_market/core/data/response/auth/feature_plan_response.dart';
import 'package:camel_market/util/auction_status_helper.dart';

/// Used when neither the server nor the chosen plan gives a live duration.
/// Matches the one-hour countdown the viewers' live list already shows.
const Duration kDefaultLiveDuration = Duration(hours: 1);

/// Plan duration types: 1 hour, 2 day, 3 week, 4 month.
Duration liveDurationFromPlan(FeaturePlan? plan) {
  if (plan == null || plan.isLifetime) return kDefaultLiveDuration;

  final value = plan.durationValue;
  if (value == null || value <= 0) return kDefaultLiveDuration;

  switch (plan.durationType) {
    case 1:
      return Duration(hours: value);
    case 2:
      return Duration(days: value);
    case 3:
      return Duration(days: value * 7);
    case 4:
      return Duration(days: value * 30);
    default:
      return kDefaultLiveDuration;
  }
}

/// Reads the live's end time if the server sends one, under any of the
/// spellings the API uses elsewhere.
DateTime? parseLiveEndTime(dynamic json) {
  if (json is! Map) return null;

  const keys = [
    'end_Time',
    'endTime',
    'ends_At',
    'endsAt',
    'end_At',
    'endAt',
    'expires_At',
    'expiresAt',
  ];

  for (final key in keys) {
    final raw = json[key];
    if (raw == null) continue;
    try {
      final parsed = parseAuctionDate(raw);
      if (parsed != null) return parsed;
    } catch (_) {}
  }
  return null;
}
