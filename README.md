# Dairy Delivery — Mobile App (Flutter)

One app with two experiences: **customers** (subscribe, calendar, wallet, offers, complaints) and **riders** (route, deliveries with photo proof, works offline). English and Hindi, light/dark theme.

## Architecture
- State management: **BLoC / Cubit** (`flutter_bloc`) — no `setState`
- Local storage: **SQLite** (`sqflite`) for settings, session, rider offline queue and route cache
- Layout: `lib/core` (config, database, network, theme, l10n) and `lib/features/{auth,consumer,rider}` with `presentation/bloc` per feature

## Requirements
- Flutter SDK (stable, Dart 3+)

## Run
```bash
flutter create .          # one-off: generates android/ and ios/ if missing
flutter pub get
flutter run               # uses the deployed backend
flutter run --dart-define=API_BASE_URL=http://localhost:4000    # iOS simulator + local backend
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000     # Android emulator + local backend
flutter analyze
flutter test
```
Default backend: `https://dairy-delivery-api.onrender.com` (free Render plan — the first request after idle can take ~30 s).

## Demo logins (OTP `123456`)
- Customers: `9000000001` … `9000000020`
- Riders: `9100000001`, `9100000002`
- Any other 10-digit number becomes a new customer

## Android / iOS setup
Add after `flutter create` if missing: **INTERNET, camera and location** permissions in the Android manifest / iOS Info.plist. Plain-HTTP local backends also need `android:usesCleartextTraffic="true"`.

## Payments
Razorpay test mode is handled by the backend; without keys a mock gateway runs through the same verify-and-credit path.
