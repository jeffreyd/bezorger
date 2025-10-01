class TrackingNumberDetector {
  static String? detectShipper(String trackingNumber) {
    final cleaned = trackingNumber.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');

    // UPS: 1Z followed by 16 characters
    if (RegExp(r'^1Z[A-Z0-9]{16}$', caseSensitive: false).hasMatch(cleaned)) {
      return 'UPS';
    }

    // FedEx: 12 or 14 digits, or starts with 96
    if (RegExp(r'^\d{12}$').hasMatch(cleaned) ||
        RegExp(r'^\d{14}$').hasMatch(cleaned) ||
        RegExp(r'^96\d{20}$').hasMatch(cleaned)) {
      return 'FedEx';
    }

    // USPS: 20-22 digits, or starts with 94 (22 digits), or 9400/9205/9407/9303 patterns
    if (RegExp(r'^(94|93|92|91|82|81|71)\d{20}$').hasMatch(cleaned) ||
        RegExp(r'^[A-Z]{2}\d{9}[A-Z]{2}$').hasMatch(cleaned)) {
      return 'USPS';
    }

    // DHL: 10 or 11 digits
    if (RegExp(r'^\d{10,11}$').hasMatch(cleaned)) {
      return 'DHL';
    }

    // Amazon: Starts with TBA
    if (RegExp(r'^TBA\d{12}$', caseSensitive: false).hasMatch(cleaned)) {
      return 'Amazon';
    }

    // OnTrac: Starts with C followed by 14 digits
    if (RegExp(r'^C\d{14}$', caseSensitive: false).hasMatch(cleaned)) {
      return 'OnTrac';
    }

    return null;
  }
}
