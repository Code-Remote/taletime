/// Currency formatter utility for the app
class CurrencyFormatter {
  /// Format price string to currency display format
  static String formatPrice(String price, {
    bool showZero = true,
    bool showDecimalsOnZero = true,
    bool showCurrency = false,
  }) {
    // Normalize the price by removing currency symbols and spaces
    String normalizedPrice = price.trim().replaceAll(RegExp(r'[€$£\s]'), '');

    // Handle both comma and dot as decimal separators
    if (normalizedPrice.contains(',')) {
      normalizedPrice = normalizedPrice.replaceAll('.', '');
      normalizedPrice = normalizedPrice.replaceAll(',', '.');
    }

    double priceDouble = double.tryParse(normalizedPrice) ?? 0.0;

    if (priceDouble == 0.0) {
      if (showZero) {
        if (showCurrency) {
          if (showDecimalsOnZero) {
            return '€ 0.00';
          }
          return '€ 0';
        }

        if (showDecimalsOnZero) {
          return '0.00';
        }
        return '0';
      }
      return '';
    }

    String formattedPrice;
    if (priceDouble == priceDouble.roundToDouble() && !showDecimalsOnZero) {
      formattedPrice = priceDouble.toInt().toString();
    } else {
      formattedPrice = priceDouble.toStringAsFixed(2);
    }

    if (showCurrency) {
      return '€ $formattedPrice';
    }

    return formattedPrice;
  }
}