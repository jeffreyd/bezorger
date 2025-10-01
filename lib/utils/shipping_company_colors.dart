import 'package:flutter/material.dart';

class ShippingCompanyColors {
  static Color getColor(String company) {
    final companyLower = company.toLowerCase();

    if (companyLower.contains('ups')) {
      return const Color(0xFF351C15); // UPS dark brown
    } else if (companyLower.contains('fedex')) {
      return const Color(0xFFFF6600); // FedEx orange
    } else if (companyLower.contains('usps')) {
      return const Color(0xFF004B87); // USPS blue
    } else if (companyLower.contains('dhl')) {
      return const Color(0xFFD40511); // DHL red
    } else if (companyLower.contains('amazon')) {
      return const Color(0xFFFEBD69); // Amazon yellow
    } else if (companyLower.contains('ontrac')) {
      return const Color(0xFFD22730); // OnTrac red
    } else {
      return const Color(0xFF000000); // Other: black
    }
  }

  static Color getTextColor(String company) {
    final companyLower = company.toLowerCase();

    if (companyLower.contains('ups')) {
      return Colors.white;
    } else if (companyLower.contains('fedex')) {
      return Colors.white;
    } else if (companyLower.contains('usps')) {
      return Colors.white;
    } else if (companyLower.contains('dhl')) {
      return Colors.white;
    } else if (companyLower.contains('amazon')) {
      return Colors.black;
    } else if (companyLower.contains('ontrac')) {
      return Colors.white;
    } else {
      return Colors.white; // Other: white on black
    }
  }
}
