import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final double grams;
  const ProductCard({required this.product, required this.grams, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cals = product.caloriesForQuantity(grams);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey[100]),
              child: Center(child: Text(product.productName.isNotEmpty ? product.productName[0].toUpperCase() : '?', style: TextStyle(fontSize: 28))),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.productName, style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  Text('${grams.toStringAsFixed(0)} g • ${cals.toStringAsFixed(1)} kcal', style: TextStyle(color: Colors.grey[700])),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      _miniStat('P', product.proteinForQuantity(grams)),
                      SizedBox(width: 12),
                      _miniStat('F', product.fatForQuantity(grams)),
                      SizedBox(width: 12),
                      _miniStat('C', product.carbsForQuantity(grams)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _miniStat(String label, double val) => Row(children: [Text(label, style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(width: 6), Text(val.toStringAsFixed(1))]);
}
