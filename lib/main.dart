import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbService = await DBService.create();
  runApp(MyApp(dbService: dbService));
}

class MyApp extends StatelessWidget {
  final DBService dbService;
  const MyApp({required this.dbService, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Provider<DBService>.value(
      value: dbService,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FitScan',
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.indigo,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: AppBarTheme(
            elevation: 0,
            backgroundColor: Colors.white,
            iconTheme: IconThemeData(color: Colors.black87),
            titleTextStyle: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          cardTheme: CardTheme(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 6,
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (ctx) => HomeScreen(),
          '/scan': (ctx) => ScanScreen(),
        },
      ),
    );
  }
}
