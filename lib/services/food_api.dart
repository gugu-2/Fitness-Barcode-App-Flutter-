import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class FoodAPI {
  // Uses OpenFoodFacts public API for lookups.
  // Example: https://world.openfoodfacts.org/api/v0/product/737628064502.json
  static Future<Product?> fetchProductByBarcode(String barcode) async {
    try {
      final url = Uri.parse('https://world.openfoodfacts.org/api/v0/product/$barcode.json');
      final resp = await http.get(url).timeout(Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final j = json.decode(resp.body);
      if (j['status'] != 1) return null;
      final product = j['product'];
      final nutriments = product['nutriments'] ?? {};

      double caloriesPer100 = _toDouble(nutriments['energy-kcal_100g'] ?? nutriments['energy_100g']);
      double proteinPer100 = _toDouble(nutriments['proteins_100g'] ?? nutriments['protein_100g']);
      double fatPer100 = _toDouble(nutriments['fat_100g']);
      double carbsPer100 = _toDouble(nutriments['carbohydrates_100g'] ?? nutriments['carbohydrates_value']);

      // if any are null, fallback to 0.0 to keep consistent
      caloriesPer100 ??= 0.0;
      proteinPer100 ??= 0.0;
      fatPer100 ??= 0.0;
      carbsPer100 ??= 0.0;

      double serving = 100.0;
      if (product['serving_size'] != null) {
        // try parse something like "30g" or "1 serving (30 g)"
        final s = product['serving_size'] as String;
        final gMatch = RegExp(r'(\d+\.?\d*)\s*g').firstMatch(s);
        if (gMatch != null) serving = double.tryParse(gMatch.group(1)!) ?? serving;
      }

      return Product(
        barcode: barcode,
        productName: product['product_name'] ?? product['generic_name'] ?? 'Unknown Product',
        servingSizeGrams: serving,
        caloriesPer100g: caloriesPer100,
        proteinPer100g: proteinPer100,
        fatPer100g: fatPer100,
        carbsPer100g: carbsPer100,
      );
    } catch (e) {
      print('FoodAPI error: $e');
      return null;
    }
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
