import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:camel_market/util/constants/app_assets.dart';
import 'package:camel_market/util/widgets/custom_text.dart';
import 'package:camel_market/util/constants/app_strings.dart';

Widget dataStore({
  String? phone,
  String? name,
  String? location,
  String? city,
  String? whatsapp,
  String? description,

  /// Shown when the backend hid both numbers (guest / other country).
  Widget? hiddenContact,
}) {
  final hasContact = _hasValue(phone) || _hasValue(whatsapp);
  final rows = <Widget>[
    if (_hasValue(name))
      _infoRow(AppAssets.store, AppStrings.nameStore2, name!),
    if (_hasValue(phone))
      _infoRow(AppAssets.phone, AppStrings.numberPhone, phone!),
    if (_hasValue(whatsapp)) _infoRow(AppAssets.phone, 'واتساب : ', whatsapp!),
    if (!hasContact && hiddenContact != null) hiddenContact,
    if (_hasValue(location))
      _infoRow(AppAssets.location, AppStrings.location, location!),
    if (_hasValue(city)) _infoRow(AppAssets.location, 'المدينة : ', city!),
  ];

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: AppStrings.infoStore,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: Color(0xFF3A2F23),
        ),

        const SizedBox(height: 12),

        if (_hasValue(description)) ...[
          CustomText(
            text: description!,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xff666666),
            overflow: TextOverflow.visible,
          ),
          const SizedBox(height: 10),
        ],
        ...rows,
      ],
    ),
  );
}

Widget _infoRow(String icon, String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SvgPicture.asset(icon),
        const SizedBox(width: 6),
        Text(title),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
