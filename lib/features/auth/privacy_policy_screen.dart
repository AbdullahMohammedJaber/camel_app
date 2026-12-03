import 'package:flutter/material.dart';
import 'package:camel_market/core/server/dio_helper.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/features/auth/widget/widget_auth.dart';
import 'package:camel_market/main.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/widgets/custom_button.dart';
import 'package:camel_market/util/widgets/custom_text.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _LegalContentScreen(
      fallbackTitle: AppStrings.policyPrivacy,
      endpoint: ApiService.privacyPolicy,
    );
  }
}

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _LegalContentScreen(
      fallbackTitle: AppStrings.alshrwtWalahkam,
      endpoint: ApiService.termsAndConditions,
    );
  }
}

class _LegalContentScreen extends StatefulWidget {
  final String fallbackTitle;
  final String endpoint;

  const _LegalContentScreen({
    required this.fallbackTitle,
    required this.endpoint,
  });

  @override
  State<_LegalContentScreen> createState() => _LegalContentScreenState();
}

class _LegalContentScreenState extends State<_LegalContentScreen> {
  late Future<_LegalContent> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadContent();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_LegalContent>(
      future: _future,
      builder: (context, snapshot) {
        final title = snapshot.data?.title ?? widget.fallbackTitle;

        return Scaffold(
          appBar: AppBar(toolbarHeight: 0),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                arrowLift(context, title),
                SizedBox(height: hi * 0.01),
                const Divider(color: AppColors.border, thickness: 1),
                Expanded(child: _buildBody(snapshot)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(AsyncSnapshot<_LegalContent> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (snapshot.hasError) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              text: snapshot.error.toString(),
              fontSize: 14,
              color: AppColors.textSecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            CustomButton(
              title: AppStrings.retryTryAgain,
              radius: 8,
              onTap: () {
                setState(() => _future = _loadContent());
              },
            ),
          ],
        ),
      );
    }

    final content = snapshot.data;
    if (content == null || content.content.trim().isEmpty) {
      return const Center(
        child: CustomText(
          text: AppStrings.noExistsMhtwa,
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
      child: CustomText(
        text: content.content,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
    );
  }

  Future<_LegalContent> _loadContent() async {
    final result = await DioClient().request<Map<String, dynamic>>(
      path: widget.endpoint,
      method: 'GET',
    );

    if (result.isSuccess && result.data != null) {
      final data = result.data!['data'];
      if (data is Map<String, dynamic>) {
        return _LegalContent.fromJson(data);
      }
      throw AppStrings.failedQrahAlmhtwa;
    }

    if (result.isNoInternet) {
      throw AppStrings.noInternet;
    }

    throw result.messageAsString.isNotEmpty
        ? result.messageAsString
        : AppStrings.error_try;
  }
}

class _LegalContent {
  final String title;
  final String content;

  const _LegalContent({required this.title, required this.content});

  factory _LegalContent.fromJson(Map<String, dynamic> json) {
    return _LegalContent(
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
    );
  }
}
