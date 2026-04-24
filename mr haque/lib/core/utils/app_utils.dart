import 'package:intl/intl.dart';

class AppUtils {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatCurrency(double amount) {
    return _currencyFormat.format(amount);
  }

  static String formatDate(String dateStr, {bool hindi = false}) {
    try {
      final date = DateTime.parse(dateStr);
      if (hindi) {
        const hindiMonths = [
          'जनवरी', 'फरवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
          'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
        ];
        const hindiDays = [
          'सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'
        ];
        final dayName = hindiDays[date.weekday - 1];
        final month = hindiMonths[date.month - 1];
        return '$dayName, ${date.day} $month ${date.year}';
      }
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String formatDateShort(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String todayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  static String currentMonthString() {
    return DateFormat('yyyy-MM').format(DateTime.now());
  }

  static String monthString(DateTime date) {
    return DateFormat('yyyy-MM').format(date);
  }

  static String formatMonthYear(String month, {bool hindi = false}) {
    try {
      final date = DateTime.parse('$month-01');
      if (hindi) {
        const hindiMonths = [
          'जनवरी', 'फरवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
          'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
        ];
        return '${hindiMonths[date.month - 1]} ${date.year}';
      }
      return DateFormat('MMMM yyyy').format(date);
    } catch (e) {
      return month;
    }
  }

  static String todayHindi() {
    final now = DateTime.now();
    const hindiDays = [
      'सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'
    ];
    const hindiMonths = [
      'जनवरी', 'फरवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
      'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
    ];
    final day = hindiDays[now.weekday - 1];
    final month = hindiMonths[now.month - 1];
    return '$day, ${now.day} $month ${now.year}';
  }

  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }
}
