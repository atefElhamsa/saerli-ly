import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// الشعار الرسمي لتطبيق سعرلي LY: بطاقة سعر مدمجة مع دبوس موقع باللونين الأخضر والبرتقالي
class SaerliLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool lightText;

  const SaerliLogo({
    super.key,
    this.size = 64,
    this.showWordmark = true,
    this.lightText = false,
  });

  static const String svgMarkup = '''
<svg width="120" height="120" viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect width="120" height="120" rx="28" fill="#1B8F5A"/>
  <!-- Location Pin outer silhouette merged with Price Tag -->
  <path d="M60 16C40.1177 16 24 31.691 24 51.05C24 72.42 48.2 95.67 56.86 103.32C58.65 104.9 61.35 104.9 63.14 103.32C71.8 95.67 96 72.42 96 51.05C96 31.691 79.8823 16 60 16Z" fill="#FFFFFF"/>
  <!-- Diagonal Price Tag Ribbon inside pin -->
  <path d="M43 37C43 34.7909 44.7909 33 47 33H65.3431C66.404 33 67.4214 33.4214 68.1716 34.1716L81.8284 47.8284C83.3905 49.3905 83.3905 51.9232 81.8284 53.4853L65.4853 69.8284C63.9232 71.3905 61.3905 71.3905 59.8284 69.8284L44.1716 54.1716C43.4214 53.4214 43 52.404 43 51.3431V37Z" fill="#FF9F1C"/>
  <!-- Tag Hole / Pin Center Dot -->
  <circle cx="52.5" cy="42.5" r="4.5" fill="#1B8F5A"/>
  <!-- Price lines -->
  <rect x="57" y="51" width="14" height="3.2" rx="1.6" transform="rotate(-45 57 51)" fill="#FFFFFF"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final textColor = lightText ? Colors.white : AppColors.textPrimary;
    final subColor = lightText ? Colors.white70 : AppColors.accentDark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.string(
          svgMarkup,
          width: size,
          height: size,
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
