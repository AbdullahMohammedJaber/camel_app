/// One country of `GET Auth/GetCountries`.
///
/// The list, phone rules and exchange rates come from the backend and can
/// change there, so they are never hard-coded: see `CountryService`.
class Country {
  final int id;
  final String nameAr;
  final String nameEn;
  final String isoCode;

  /// With the plus sign, e.g. `+966`.
  final String phoneCode;

  /// Digits after the country code.
  final int phoneLength;
  final String currencyCode;
  final String currencySymbolAr;

  /// 1 KWD in this country's currency.
  final double rateFromKwd;

  const Country({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.isoCode,
    required this.phoneCode,
    required this.phoneLength,
    required this.currencyCode,
    required this.currencySymbolAr,
    required this.rateFromKwd,
  });

  static const int kuwaitId = 1;

  /// Used until `GetCountries` answers for the first time (fresh install
  /// with no internet), so the auth screens still work for Kuwait.
  static const Country kuwait = Country(
    id: kuwaitId,
    nameAr: 'الكويت',
    nameEn: 'Kuwait',
    isoCode: 'KW',
    phoneCode: '+965',
    phoneLength: 8,
    currencyCode: 'KWD',
    currencySymbolAr: 'د.ك',
    rateFromKwd: 1,
  );

  bool get isKuwait => id == kuwaitId;

  /// `phoneCode` without the plus sign, e.g. `966`.
  String get phoneCodeDigits => phoneCode.replaceAll(RegExp(r'\D'), '');

  /// The flag emoji built from the ISO code (regional indicator letters).
  String get flag {
    final code = isoCode.trim().toUpperCase();
    if (code.length != 2) return '';
    return String.fromCharCodes(
      code.codeUnits.map((unit) => 0x1F1E6 + unit - 0x41),
    );
  }

  /// The full number sent to the API, e.g. `+966512345678`.
  String fullPhone(String localNumber) => '$phoneCode${localNumber.trim()}';

  factory Country.fromJson(Map<String, dynamic> json) => Country(
    id: _readInt(json['id']) ?? 0,
    nameAr: (json['nameAr'] ?? json['name_Ar'] ?? '').toString(),
    nameEn: (json['nameEn'] ?? json['name_En'] ?? '').toString(),
    isoCode: (json['isoCode'] ?? json['iso_Code'] ?? '').toString(),
    phoneCode: _normalizePhoneCode(json['phoneCode'] ?? json['phone_Code']),
    phoneLength: _readInt(json['phoneLength'] ?? json['phone_Length']) ?? 0,
    currencyCode:
        (json['currencyCode'] ?? json['currency_Code'] ?? '').toString(),
    currencySymbolAr:
        (json['currencySymbolAr'] ?? json['currency_Symbol_Ar'] ?? '')
            .toString(),
    rateFromKwd: _readDouble(json['rateFromKwd'] ?? json['rate_From_Kwd']) ?? 1,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nameAr': nameAr,
    'nameEn': nameEn,
    'isoCode': isoCode,
    'phoneCode': phoneCode,
    'phoneLength': phoneLength,
    'currencyCode': currencyCode,
    'currencySymbolAr': currencySymbolAr,
    'rateFromKwd': rateFromKwd,
  };

  /// Reads the `data` list of the response; skips broken entries.
  static List<Country> listFromPayload(dynamic payload) {
    final data = payload is Map ? payload['data'] : payload;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => Country.fromJson(Map<String, dynamic>.from(item)))
        .where((country) => country.id > 0 && country.phoneLength > 0)
        .toList();
  }

  static String _normalizePhoneCode(dynamic value) {
    final digits = (value ?? '').toString().replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? '' : '+$digits';
  }

  static int? _readInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static double? _readDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  @override
  bool operator ==(Object other) => other is Country && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
