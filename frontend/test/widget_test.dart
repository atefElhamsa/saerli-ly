import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saerli_ly/core/localization/app_strings.dart';
import 'package:saerli_ly/core/theme/app_theme.dart';
import 'package:saerli_ly/core/utils/formatters.dart';
import 'package:saerli_ly/core/widgets/app_button.dart';
import 'package:saerli_ly/core/widgets/app_feedback_dialog.dart';
import 'package:saerli_ly/core/widgets/product_card.dart';

void main() {
  group('AppFormatters', () {
    test('formats Libyan Dinar price with د.ل', () {
      expect(AppFormatters.formatPrice(12.5), '12.50 ${AppStrings.currency}');
      expect(AppFormatters.formatPrice(1250), '1,250.00 ${AppStrings.currency}');
    });

    test('formats distance in km', () {
      expect(AppFormatters.formatDistance(2.4), '2.4 ${AppStrings.kmUnit}');
    });

    test('validates Libyan phone numbers accurately', () {
      expect(AppFormatters.validateLibyanPhone('0912345678'), isNull);
      expect(AppFormatters.validateLibyanPhone('+218922345678'), isNull);
      expect(AppFormatters.validateLibyanPhone('0951234567'), isNull);
      expect(AppFormatters.validateLibyanPhone('12345'), isNotNull);
      expect(AppFormatters.validateLibyanPhone(''), isNotNull);
    });
  });

  group('Shared UI Components', () {
    testWidgets('ProductCard displays Arabic price, unit, shop, and distance',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: ProductCard(
                id: 1,
                name: 'زيت ذرة عافية',
                price: 11.9,
                unit: 'لتر',
                expiryDate: '2027-01-15',
                shopName: 'سوق البركة',
                distanceKm: 2.4,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('زيت ذرة عافية'), findsOneWidget);
      expect(find.text('11.90 د.ل'), findsOneWidget);
      expect(find.text('سوق البركة'), findsOneWidget);
      expect(find.text('2.4 كم'), findsOneWidget);
    });

    testWidgets('AppButton shows loading spinner when isLoading is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppButton(
              label: AppStrings.save,
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(AppStrings.save), findsNothing);
    });

    testWidgets('AppFeedbackDialog shows once and prevents duplicate stacking',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  AppFeedbackDialog.showSuccess(context, 'تم الحفظ');
                  AppFeedbackDialog.showSuccess(context, 'تم الحفظ');
                },
                child: const Text('trigger'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      expect(find.byType(AppFeedbackDialog), findsOneWidget);
      expect(find.text(AppStrings.feedbackSuccessTitle), findsOneWidget);
      expect(find.text('تم الحفظ'), findsOneWidget);

      await tester.tap(find.text(AppStrings.ok));
      await tester.pumpAndSettle();

      expect(find.byType(AppFeedbackDialog), findsNothing);
    });
  });
}
