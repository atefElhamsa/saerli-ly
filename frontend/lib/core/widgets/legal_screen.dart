import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../theme/app_spacing.dart';

class LegalScreen extends StatelessWidget {
  final String title;
  final String content;

  const LegalScreen({
    super.key,
    required this.title,
    required this.content,
  });

  factory LegalScreen.privacy() => const LegalScreen(
        title: AppStrings.privacyPolicy,
        content: AppStrings.privacyPolicyContent,
      );

  factory LegalScreen.terms() => const LegalScreen(
        title: AppStrings.termsOfUse,
        content: AppStrings.termsOfUseContent,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              content,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ),
    );
  }
}
