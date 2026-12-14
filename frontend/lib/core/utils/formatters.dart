import 'package:intl/intl.dart';
import '../localization/app_strings.dart';

abstract final class AppFormatters {
  static final NumberFormat _priceFormat = NumberFormat('#,##0.00', 'en');
  static final NumberFormat _distanceFormat = NumberFormat('0.0', 'en');
  static final DateFormat _dateFormat = DateFormat('yyyy/MM/dd');

  static String formatPrice(double price) {
    return '${_priceFormat.format(price)} ${AppStrings.currency}';
  }

  static String formatDistance(double distanceKm) {
    return '${_distanceFormat.format(distanceKm)} ${AppStrings.kmUnit}';
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatDateString(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    return formatDate(parsed);
  }

  static String? validateLibyanPhone(String? value) {
    final raw = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (raw.isEmpty) return AppStrings.errRequiredField;

    String normalized = raw;
    if (normalized.startsWith('+218')) {
      normalized = normalized.substring(4);
    } else if (normalized.startsWith('00218')) {
      normalized = normalized.substring(5);
    }
    if (normalized.length == 9 && normalized.startsWith('9')) {
      normalized = '0$normalized';
    }

    final valid = RegExp(r'^09[1-6]\d{7}$').hasMatch(normalized);
    return valid ? null : AppStrings.errInvalidPhone;
  }
}
