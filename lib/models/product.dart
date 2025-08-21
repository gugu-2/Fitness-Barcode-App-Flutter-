class Product {
  final String barcode;
  final String productName;
  final double servingSizeGrams; // typical serving
  final double caloriesPer100g;
  final double proteinPer100g;
  final double fatPer100g;
  final double carbsPer100g;
  final DateTime scannedAt;

  Product({
    required this.barcode,
    required this.productName,
    required this.servingSizeGrams,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.fatPer100g,
    required this.carbsPer100g,
    DateTime? scannedAt,
  }) : scannedAt = scannedAt ?? DateTime.now();

  double caloriesForQuantity(double grams) => caloriesPer100g * grams / 100.0;
  double proteinForQuantity(double grams) => proteinPer100g * grams / 100.0;
  double fatForQuantity(double grams) => fatPer100g * grams / 100.0;
  double carbsForQuantity(double grams) => carbsPer100g * grams / 100.0;

  Map<String, dynamic> toMap() => {
    'barcode': barcode,
    'productName': productName,
    'servingSizeGrams': servingSizeGrams,
    'caloriesPer100g': caloriesPer100g,
    'proteinPer100g': proteinPer100g,
    'fatPer100g': fatPer100g,
    'carbsPer100g': carbsPer100g,
    'scannedAt': scannedAt.millisecondsSinceEpoch,
  };

  factory Product.fromMap(Map<String, dynamic> m) => Product(
    barcode: m['barcode'] as String,
    productName: m['productName'] as String,
    servingSizeGrams: (m['servingSizeGrams'] as num).toDouble(),
    caloriesPer100g: (m['caloriesPer100g'] as num).toDouble(),
    proteinPer100g: (m['proteinPer100g'] as num).toDouble(),
    fatPer100g: (m['fatPer100g'] as num).toDouble(),
    carbsPer100g: (m['carbsPer100g'] as num).toDouble(),
    scannedAt: DateTime.fromMillisecondsSinceEpoch(m['scannedAt'] as int),
  );
}
