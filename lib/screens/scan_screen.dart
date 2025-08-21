import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../services/food_api.dart';
import '../services/db_service.dart';
import '../models/product.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _processing = false;
  String? _message;

  void _handleBarcode(String code) async {
    if (_processing) return;
    setState(() { _processing = true; _message = 'Looking up barcode...'; });

    final db = Provider.of<DBService>(context, listen: false);
    Product? p = await db.getProductByBarcode(code);
    if (p == null) {
      // try fetch from API
      final fetched = await FoodAPI.fetchProductByBarcode(code);
      if (fetched != null) {
        p = fetched;
        await db.insertOrReplaceProduct(p);
      }
    }

    if (p == null) {
      setState(() { _message = 'Product not found. You can add it manually later.'; _processing = false; });
      await Future.delayed(Duration(seconds: 2));
      setState(() { _processing = false; });
      return;
    }

    // Ask user quantity to add
    final qty = await showDialog<double?>(context: context, builder: (ctx) {
      double grams = p!.servingSizeGrams > 0 ? p.servingSizeGrams : 100.0;
      return AlertDialog(
        title: Text('Add "${p.productName}"'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Serving size (grams)'),
          TextFormField(
            initialValue: grams.toStringAsFixed(0),
            keyboardType: TextInputType.number,
            onChanged: (v) { grams = double.tryParse(v) ?? grams; },
          ),
          SizedBox(height: 10),
          Text('Calories ~ ' + p.caloriesForQuantity(grams).toStringAsFixed(1) + ' kcal'),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, null), child: Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, grams), child: Text('Add')),
        ],
      );
    });

    if (qty != null) {
      await db.addConsumed(p.barcode, qty);
      setState(() { _message = 'Added ${p.productName} — ${qty.toStringAsFixed(0)} g'; });
    } else {
      setState(() { _message = 'Cancelled'; });
    }

    await Future.delayed(Duration(milliseconds: 700));
    setState(() { _processing = false; });

    // After short delay pop back so home reloads
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Scan product')),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  allowDuplicates: false,
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    if (barcodes.isNotEmpty) {
                      final code = barcodes.first.rawValue ?? '';
                      if (code.trim().isNotEmpty) _handleBarcode(code);
                    }
                  },
                ),
                if (_processing)
                  Positioned.fill(child: Container(color: Colors.black26, child: Center(child: CircularProgressIndicator()))),
              ],
            ),
          ),
          Container(
            height: 86,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text(_message ?? 'Point camera at barcode/QR on the package')),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
