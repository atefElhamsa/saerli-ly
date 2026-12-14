import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';

enum AppFeedbackType { success, error, warning }

/// نافذة تنبيه مخصصة للنجاح أو الخطأ تمنع التكرار والتكدس عند الضغط المتكرر
class AppFeedbackDialog extends StatelessWidget {
  final AppFeedbackType type;
  final String title;
  final String message;
  final String buttonLabel;

  const AppFeedbackDialog({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    this.buttonLabel = AppStrings.ok,
  });

  static bool _isOpen = false;
  static String? _lastMessage;
  static DateTime? _lastClosedAt;

  static Future<void> showSuccess(
    BuildContext context,
    String message, {
    String? title,
  }) {
    return show(
      context,
      type: AppFeedbackType.success,
      title: title ?? AppStrings.feedbackSuccessTitle,
      message: message,
    );
  }

  static Future<void> showError(
    BuildContext context,
    String message, {
    String? title,
  }) {
    return show(
      context,
      type: AppFeedbackType.error,
      title: title ?? AppStrings.feedbackErrorTitle,
      message: message,
    );
  }

  static Future<void> showWarning(
    BuildContext context,
    String message, {
    String? title,
  }) {
    return show(
      context,
      type: AppFeedbackType.warning,
      title: title ?? AppStrings.feedbackWarningTitle,
      message: message,
    );
  }

  static Future<void> show(
    BuildContext context, {
    required AppFeedbackType type,
    required String title,
    required String message,
    String buttonLabel = AppStrings.ok,
  }) async {
    if (!context.mounted || _isOpen) return;

    final now = DateTime.now();
    if (_lastMessage == message &&
        _lastClosedAt != null &&
        now.difference(_lastClosedAt!).inMilliseconds < 800) {
      return;
    }

    _isOpen = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => AppFeedbackDialog(
          type: type,
          title: title,
          message: message,
          buttonLabel: buttonLabel,
        ),
      );
    } finally {
      _isOpen = false;
      _lastMessage = message;
      _lastClosedAt = DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final (Color color, Color softColor, IconData icon, AppButtonVariant btnVariant) =
        switch (type) {
      AppFeedbackType.success => (
          AppColors.success,
          AppColors.successLight,
          Icons.check_rounded,
          AppButtonVariant.primary,
        ),
      AppFeedbackType.error => (
          AppColors.error,
          AppColors.errorLight,
          Icons.close_rounded,
          AppButtonVariant.danger,
        ),
      AppFeedbackType.warning => (
          AppColors.accentDark,
          AppColors.warningLight,
          Icons.priority_high_rounded,
          AppButtonVariant.accent,
        ),
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: softColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 30),
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.6, 0.6),
                    duration: 240.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 180.ms),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: buttonLabel,
                variant: btnVariant,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 180.ms).scale(
              begin: const Offset(0.92, 0.92),
              duration: 200.ms,
              curve: Curves.easeOutCubic,
            ),
      ),
    );
  }
}
