class Package {
  final int? id;
  final String label;
  final String shippingCompany;
  final String trackingNumber;
  final DateTime dateAdded;
  final int expectedDaysUntilDelivery;

  Package({
    this.id,
    required this.label,
    required this.shippingCompany,
    required this.trackingNumber,
    required this.dateAdded,
    required this.expectedDaysUntilDelivery,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'shippingCompany': shippingCompany,
      'trackingNumber': trackingNumber,
      'dateAdded': dateAdded.toIso8601String(),
      'expectedDaysUntilDelivery': expectedDaysUntilDelivery,
    };
  }

  factory Package.fromMap(Map<String, dynamic> map) {
    return Package(
      id: map['id'] as int?,
      label: map['label'] as String,
      shippingCompany: map['shippingCompany'] as String,
      trackingNumber: map['trackingNumber'] as String? ?? '',
      dateAdded: DateTime.parse(map['dateAdded'] as String),
      expectedDaysUntilDelivery: map['expectedDaysUntilDelivery'] as int,
    );
  }

  Package copyWith({
    int? id,
    String? label,
    String? shippingCompany,
    String? trackingNumber,
    DateTime? dateAdded,
    int? expectedDaysUntilDelivery,
  }) {
    return Package(
      id: id ?? this.id,
      label: label ?? this.label,
      shippingCompany: shippingCompany ?? this.shippingCompany,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      dateAdded: dateAdded ?? this.dateAdded,
      expectedDaysUntilDelivery: expectedDaysUntilDelivery ?? this.expectedDaysUntilDelivery,
    );
  }
}
