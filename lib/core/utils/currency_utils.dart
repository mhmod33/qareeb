class CurrencyUtils {
  static const String _currencyCode = 'EGP';
  static const String _currencySymbol = 'ج.م';
  static const String _currencyName = 'جنيه مصري';
  static const String _currencyNameAr = 'جنيه مصري';
  static const String _currencySymbolAr = 'ج.م';

  static String formatPrice(double amount) {
    return '${amount.toStringAsFixed(2)} $_currencySymbolAr';
  }

  static String formatPriceWithSymbol(double amount) {
    return '${amount.toStringAsFixed(2)} $_currencySymbolAr';
  }

  static String formatPriceCompact(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)} ألف $_currencySymbolAr';
    }
    return '${amount.toStringAsFixed(0)} $_currencySymbolAr';
  }

  static String getCurrencySymbol() {
    return _currencySymbolAr;
  }

  static String getCurrencyCode() {
    return _currencyCode;
  }

  static String getCurrencyName() {
    return _currencyNameAr;
  }

  // For display in contexts where you need the full currency info
  static Map<String, String> getCurrencyInfo() {
    return {
      'code': _currencyCode,
      'symbol': _currencySymbolAr,
      'name': _currencyNameAr,
    };
  }
}
