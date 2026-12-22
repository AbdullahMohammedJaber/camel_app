import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// The country code inside a phone field: flag and `+966`. With [onTap]
/// it opens the country list (arrow shown); without it, it is fixed.
class CountryPhonePrefix extends StatelessWidget {
  final Country country;
  final VoidCallback? onTap;

  const CountryPhonePrefix({super.key, required this.country, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: onTap != null ? 96 : 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (country.flag.isNotEmpty) ...[
                Text(country.flag, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 4),
              ],
              CustomText(
                text: country.phoneCode,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.black,
              ),
              if (onTap != null) ...[
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: Colors.grey.shade700,
                ),
              ],
              const SizedBox(width: 6),
              Container(width: 1, height: 24, color: AppColors.border),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet listing the countries of `Auth/GetCountries`.
/// Returns the chosen one, or null when closed.
Future<Country?> showCountryPicker(
  BuildContext context, {
  required Country selected,
  String? note,
}) {
  CountryService.instance.load();
  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              const CustomText(
                text: AppStrings.chooseCountry,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              if (note != null) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomText(
                    text: note,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Flexible(
                child: ValueListenableBuilder<List<Country>>(
                  valueListenable: CountryService.instance.countries,
                  builder: (context, countries, _) {
                    return ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: countries.length,
                      separatorBuilder:
                          (_, __) => const Divider(
                            height: 1,
                            indent: 20,
                            endIndent: 20,
                            color: AppColors.border,
                          ),
                      itemBuilder: (context, index) {
                        final country = countries[index];
                        final isSelected = country.id == selected.id;
                        return ListTile(
                          onTap: () => Navigator.pop(context, country),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          leading: Text(
                            country.flag,
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: CustomText(
                            text: country.nameAr,
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color:
                                isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: CustomText(
                                  text: country.phoneCode,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Validates a local number (without the country code) for [country],
/// as the backend does: right length, digits only, no leading zero.
/// [strict] (signup) also refuses obviously fake numbers.
String? validateLocalPhone(
  String value,
  Country country, {
  bool strict = false,
}) {
  final phone = value.trim();
  if (phone.isEmpty) return AppStrings.requiredInput;
  if (phone.contains(RegExp(r'\D'))) {
    return AppStrings.numberPhoneMustAnYhtwyOnNumbersFqt;
  }
  if (phone.startsWith('0')) {
    return AppStrings.aktbAlrqmWithoutZeroInStartWbdwn;
  }
  if (phone.length != country.phoneLength) {
    return AppStrings.phoneMustBeDigits(country.phoneLength);
  }
  if (country.isKuwait && !RegExp(r'^[569]').hasMatch(phone)) {
    return AppStrings.kuwaitiPhoneMustStartWith569;
  }
  if (strict) {
    if (RegExp(r'^(\d)\1+$').hasMatch(phone)) {
      return AppStrings.numberPhoneNotValid;
    }
    const sequences = '01234567890';
    const reversed = '09876543210';
    if (sequences.contains(phone) || reversed.contains(phone)) {
      return AppStrings.numberPhoneNotValid;
    }
  }
  return null;
}

/// `+966512345678` → `+966 512345678` for display (falls back to [phone]).
String displayPhoneWithCode(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  final countries = [...CountryService.instance.countries.value]
    ..sort((a, b) => b.phoneCodeDigits.length - a.phoneCodeDigits.length);
  for (final country in countries) {
    final code = country.phoneCodeDigits;
    if (code.isNotEmpty &&
        digits.startsWith(code) &&
        digits.length == code.length + country.phoneLength) {
      return '+$code ${digits.substring(code.length)}';
    }
  }
  return phone;
}
