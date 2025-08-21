# Fitness Barcode App (Flutter) - Skeleton Code

This is a complete codebase skeleton for a **mobile-first** Flutter app that scans barcodes / QR codes on food packages, fetches nutrition information (via OpenFoodFacts when online), stores products in a local SQLite database and updates a daily calorie / macro tracker — all processing is done on the mobile device after fetching and caching product info.

## Features included in this skeleton
- Modern white + futuristic UI theme (Material theming).
- Barcode scanning screen (uses `mobile_scanner` plugin).
- Fetch product nutrition from OpenFoodFacts API (online) and fallback for unknown product.
- Local caching of scanned product details in SQLite using `sqflite` + `path_provider`.
- Daily tracker that aggregates calories, protein, fat, carbs for the current day.
- Add custom quantity when adding a product (grams/serving).
- Code separated into screens, models and services for clarity.

## How to run
1. Install Flutter (stable channel). Ensure `flutter` is in PATH.
2. From this project folder run:
   ```bash
   flutter pub get
   flutter run
   ```
3. On Android/iOS device or emulator with camera permission. The scanner will request camera permission at runtime.

## Notes
- The project fetches product data from OpenFoodFacts API at:
  `https://world.openfoodfacts.org/api/v0/product/<barcode>.json`
  Ensure device has internet for first-time lookups. After lookup, product is cached locally for offline use.
- You can modify or extend the UI and DB schema to fit your fitness app.

## Files included
- `lib/main.dart` - app entry, theming and routing
- `lib/screens/home_screen.dart` - daily tracker & consumed list
- `lib/screens/scan_screen.dart` - barcode scanner UI
- `lib/models/product.dart` - Product / Nutrition model
- `lib/services/db_service.dart` - SQLite helper
- `lib/services/food_api.dart` - wrapper for OpenFoodFacts API
- `lib/widgets/product_card.dart` - product display widget

This is a skeleton ready to be expanded into your main fitness application. The processing (calculation of calories per quantity, aggregation into daily totals, caching) is all done on-device using local DB.

Enjoy — customize the futuristic UI to taste!

License: MIT
