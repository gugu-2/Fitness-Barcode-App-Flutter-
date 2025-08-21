import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/db_service.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double totalCalories = 0, totalProtein = 0, totalFat = 0, totalCarbs = 0;
  List<Map<String, dynamic>> consumed = [];

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    final db = Provider.of<DBService>(context, listen: false);
    final list = await db.consumedForDate(DateTime.now());
    double cals = 0, prot = 0, fat = 0, carbs = 0;
    List<Map<String, dynamic>> display = [];
    for (var row in list) {
      final barcode = row['barcode'] as String;
      final grams = (row['grams'] as num).toDouble();
      final p = await db.getProductByBarcode(barcode);
      if (p != null) {
        cals += p.caloriesForQuantity(grams);
        prot += p.proteinForQuantity(grams);
        fat += p.fatForQuantity(grams);
        carbs += p.carbsForQuantity(grams);
        display.add({'product': p, 'grams': grams, 'addedAt': row['addedAt']});
      }
    }
    setState(() {
      totalCalories = cals;
      totalProtein = prot;
      totalFat = fat;
      totalCarbs = carbs;
      consumed = display;
    });
  }

  String _fmt(double v) => v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final today = DateFormat.yMMMd().format(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text('FitScan — $today'),
        actions: [
          IconButton(
            icon: Icon(Icons.qr_code_scanner),
            onPressed: () => Navigator.pushNamed(context, '/scan').then((_) => _loadToday()),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            SizedBox(height: 12),
            Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statColumn('Calories', _fmt(totalCalories)),
                    _statColumn('Protein (g)', _fmt(totalProtein)),
                    _statColumn('Fat (g)', _fmt(totalFat)),
                    _statColumn('Carbs (g)', _fmt(totalCarbs)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18),
            Text('Consumed', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            if (consumed.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('No items scanned today. Tap the scan icon to add.')),
              ),
            ...consumed.map((c) => ProductCard(product: c['product'] as Product, grams: c['grams'] as double)).toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/scan').then((_) => _loadToday()),
        label: Text('Scan & Add'),
        icon: Icon(Icons.camera_alt),
      ),
    );
  }

  Widget _statColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }
}
