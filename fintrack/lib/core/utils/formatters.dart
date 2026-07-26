// FinTrack - Formatters & Utilities
import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'ar_EG',
    symbol: 'ج.م',
    decimalDigits: 2,
  );

  static final _compactFormat = NumberFormat.compactCurrency(
    locale: 'ar_EG',
    symbol: 'ج.م',
    decimalDigits: 1,
  );

  /// Format amount as EGP currency
  static String format(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format amount in compact form (e.g., 1.5K)
  static String formatCompact(double amount) {
    return _compactFormat.format(amount);
  }

  /// Format amount without symbol
  static String formatNumber(double amount) {
    return NumberFormat('#,##0.00', 'ar_EG').format(amount);
  }

  /// Parse amount string to double
  static double parse(String amount) {
    return double.parse(
      amount
          .replaceAll(',', '')
          .replaceAll('ج.م', '')
          .replaceAll('EGP', '')
          .trim(),
    );
  }
}

class DateFormatter {
  /// Format as "اليوم 3:45 م" or "أمس" or date
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'اليوم ${DateFormat('h:mm a', 'ar').format(date)}';
    } else if (dateOnly == yesterday) {
      return 'أمس ${DateFormat('h:mm a', 'ar').format(date)}';
    } else if (now.difference(date).inDays < 7) {
      final weekdays = [
        'الإثنين',
        'الثلاثاء',
        'الأربعاء',
        'الخميس',
        'الجمعة',
        'السبت',
        'الأحد'
      ];
      return '${weekdays[date.weekday - 1]} ${DateFormat('h:mm a', 'ar').format(date)}';
    } else {
      return DateFormat('yyyy/MM/dd', 'ar').format(date);
    }
  }

  /// Format as full date
  static String formatFull(DateTime date) {
    return DateFormat('yyyy/MM/dd h:mm a', 'ar').format(date);
  }

  /// Format as date only
  static String formatDate(DateTime date) {
    return DateFormat('yyyy/MM/dd', 'ar').format(date);
  }

  /// Format as time only
  static String formatTime(DateTime date) {
    return DateFormat('h:mm a', 'ar').format(date);
  }

  /// Format for reports (Arabic month name)
  static String formatMonthYear(DateTime date) {
    final months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  /// Get date range for period
  static (DateTime, DateTime) getDateRange(String period) {
    final now = DateTime.now();
    switch (period) {
      case 'today':
        final start = DateTime(now.year, now.month, now.day);
        return (start, now);
      case 'week':
        return (now.subtract(const Duration(days: 7)), now);
      case 'month':
        return (DateTime(now.year, now.month, 1), now);
      case 'year':
        return (DateTime(now.year, 1, 1), now);
      default:
        return (DateTime(now.year, now.month, 1), now);
    }
  }
}

class MaskingUtils {
  /// Mask account number (show last 4 digits)
  static String maskAccountNumber(String number) {
    if (number.length <= 4) return number;
    return '****${number.substring(number.length - 4)}';
  }

  /// Mask phone number
  static String maskPhoneNumber(String phone) {
    if (phone.length < 7) return phone;
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 4)}';
  }

  /// Mask email
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return email;
    return '${name.substring(0, 2)}${'*' * (name.length - 2)}@$domain';
  }
}
