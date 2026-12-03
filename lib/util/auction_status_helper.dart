import 'package:camel_market/util/constants/app_strings.dart';

enum AuctionServerStatus {
  draft(1),
  active(2),
  ended(3),
  cancelled(4),
  unknown(null);

  final int? value;
  const AuctionServerStatus(this.value);

  static AuctionServerStatus fromValue(num? value) {
    switch (value?.toInt()) {
      case 1:
        return AuctionServerStatus.draft;
      case 2:
        return AuctionServerStatus.active;
      case 3:
        return AuctionServerStatus.ended;
      case 4:
        return AuctionServerStatus.cancelled;
      default:
        return AuctionServerStatus.unknown;
    }
  }

  bool get isActive => this == AuctionServerStatus.active;
  bool get isEnded => this == AuctionServerStatus.ended;
  bool get isCancelled => this == AuctionServerStatus.cancelled;
  bool get isDraft => this == AuctionServerStatus.draft;
  bool get isClosed => isEnded || isCancelled;

  String get label {
    switch (this) {
      case AuctionServerStatus.draft:
        return AppStrings.draft;
      case AuctionServerStatus.active:
        return AppStrings.activeAlan;
      case AuctionServerStatus.ended:
        return AppStrings.ended;
      case AuctionServerStatus.cancelled:
        return AppStrings.mlghy;
      case AuctionServerStatus.unknown:
        return AppStrings.notKnown;
    }
  }
}

DateTime? parseAuctionDate(dynamic rawDate) {
  if (rawDate == null) return null;

  final value = rawDate.toString().trim();
  if (value.isEmpty) return null;

  final hasTimeZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(value);
  final normalized = hasTimeZone ? value : '${value}Z';

  return DateTime.parse(normalized).toLocal();
}
