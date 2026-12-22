import 'package:flutter/material.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';
import 'package:camel_market/features/customer/root/root_customer_screen.dart';
import 'package:camel_market/features/shared/widgets/country_widgets.dart';
import 'package:camel_market/managment/country/country_service.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/route.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

/// First launch as a guest: the country to browse (sent as X-Country-Id
/// until login). Kuwait is selected by default. Shown once; the home
/// country chip changes it later.
class ChooseCountryScreen extends StatefulWidget {
  const ChooseCountryScreen({super.key});

  @override
  State<ChooseCountryScreen> createState() => _ChooseCountryScreenState();
}

class _ChooseCountryScreenState extends State<ChooseCountryScreen> {
  int _selectedId = CountryService.instance.guestCountryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    CountryService.instance.load();
  }

  Future<void> _continue() async {
    if (_saving) return;
    setState(() => _saving = true);
    await CountryService.instance.setGuestCountry(_selectedId);
    toRemoveAll(const RootCustomerScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(toolbarHeight: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 28),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.public_rounded,
                    size: 36,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const CustomText(
                text: AppStrings.chooseYourCountry,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const CustomText(
                text: AppStrings.chooseYourCountryHint,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                textAlign: TextAlign.center,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ValueListenableBuilder<List<Country>>(
                  valueListenable: CountryService.instance.countries,
                  builder: (context, countries, _) {
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: countries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final country = countries[index];
                        return _CountryTile(
                          country: country,
                          selected: country.id == _selectedId,
                          onTap: () => setState(() => _selectedId = country.id),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                title: _saving ? true : AppStrings.continueLabel,
                onTap: _continue,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryTile extends StatelessWidget {
  final Country country;
  final bool selected;
  final VoidCallback onTap;

  const _CountryTile({
    required this.country,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color:
                selected
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              width: selected ? 1.4 : 1,
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Center(child: CountryFlag(country: country, width: 28)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomText(
                  text: country.nameAr,
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 22,
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
