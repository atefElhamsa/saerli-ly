import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// الشعار الرسمي لتطبيق سعرلي LY
class AppLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool lightText;

  const AppLogo({
    super.key,
    this.size = 64,
    this.showWordmark = true,
    this.lightText = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = lightText ? Colors.white : AppColors.textPrimary;
    final subColor = lightText ? Colors.white70 : AppColors.accentDark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/logo/logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
        if (showWordmark) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'سعرلي',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'LY',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            AppStrings.appEnglishName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: subColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}
