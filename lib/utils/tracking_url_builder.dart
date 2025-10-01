class TrackingUrlBuilder {
  static String? buildUrl(String shippingCompany, String trackingNumber) {
    if (trackingNumber.isEmpty) return null;

    final companyLower = shippingCompany.toLowerCase();

    if (companyLower.contains('ups')) {
      return 'https://www.ups.com/track?tracknum=$trackingNumber';
    } else if (companyLower.contains('fedex')) {
      return 'https://www.fedex.com/fedextrack/?trknbr=$trackingNumber';
    } else if (companyLower.contains('usps')) {
      return 'https://tools.usps.com/go/TrackConfirmAction?tLabels=$trackingNumber';
    } else if (companyLower.contains('dhl')) {
      return 'https://www.dhl.com/en/express/tracking.html?AWB=$trackingNumber';
    } else if (companyLower.contains('amazon')) {
      return 'https://track.amazon.com/tracking/$trackingNumber';
    } else if (companyLower.contains('ontrac')) {
      return 'https://www.ontrac.com/tracking/?number=$trackingNumber';
    }

    // Default: return null for unknown carriers
    return null;
  }
}
