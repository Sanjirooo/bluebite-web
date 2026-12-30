# BlueBite

A restaurant ordering app built with Flutter. Customers browse the menu, order and choose a pickup time. The restaurant manages its menu, stock and orders in the same app.

**[Try the live demo](https://sanjirooo.github.io/bluebite/)**. Choose "Demo pelanggan" for the customer side or "Demo admin" for the restaurant side. No sign-up needed. The app is in Indonesian.

## What it does

**Customer**
- Search and filter the menu, pick a spice level and quantity
- Cart that checks stock and price again before checkout
- Pickup as soon as possible, or scheduled up to 3 days ahead within opening hours
- Travel time estimate from a landmark to the restaurant
- Order history with a receipt for each order

**Admin**
- Add, edit and delete menu items and stock
- Move orders from new to processing, ready and completed, or cancel them
- Cancelled orders return their stock automatically

## Built with

- Flutter and Dart
- Hive for data stored on the device
- OpenStreetMap Nominatim for place search and OSRM for the driving route

## Run it

```bash
flutter pub get
flutter run
```

Run the tests with `flutter test`.

## Good to know

- Payments are simulated. The QR image is a placeholder.
- The restaurant address is fictional. The travel estimate uses Monas in Jakarta as the destination.
- Orders and accounts stay on your own device or browser.
- The admin login is for the demo only: `admin` / `admin123`.

Design and development by Sanjiro Ozara Liu Tama. Submitted as a group final project (three students) for Mobile Programming at Universitas Tarumanagara, December 2026.
