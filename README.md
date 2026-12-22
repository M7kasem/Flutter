# FODA — Refactored Flutter Food Delivery Course Project

> **Attribution:** Adapted and refactored from the open-source [`edemekong/foda`](https://github.com/edemekong/foda) repository for a Flutter student course project.

## Overview
This project simplifies the full FODA food delivery codebase into a focused, offline-friendly 3-screen Flutter application aligned with course fundamentals (OOP Dart models, layouts & composition, `setState`, `Cubit`/`flutter_bloc`, local persistent credential storage, and `try/catch/finally` async error handling) without requiring Firebase, payment gateways, or live map SDKs.

## Core Features
1. **Welcome Screen & Local Credentials Database (`lib/views/welcome_screen.dart` & `lib/repositories/local_auth_repository.dart`):**
   - Branded FODA entry screen with **Create Account** / **Sign In** mode toggle, `TextField` (`OutlineInputBorder`), input validation, passcode visibility toggle (`setState()`), and **Keep me signed in** option.
   - Persists registered user accounts and active session locally via `SharedPreferences` (`LocalAuthRepository implements AuthRepository`), compatible across Android, iOS, and Web.
2. **Food Catalog Overview (`lib/views/food_catalog_screen.dart`):**
   - Loads menu items asynchronously from `MockFoodRepository` (`Future.delayed` latency + `CircularProgressIndicator` + `try / catch / finally` error handling with Retry).
   - Supports debounced local search, category filtering (`All`, `Salads`, `Sides`, `Bowls`), reactive cart quantity controls, and **Sign Out**.
3. **Shopping Cart (`lib/views/cart_screen.dart`):**
   - Managed by `CartCubit` (`flutter_bloc` + `equatable`) with `BlocProvider` and `BlocBuilder`.
   - Allows incrementing/decrementing items, clearing the cart, viewing totals, and confirming orders via a non-dismissible summary dialog.

## Known Coursework Limitations
- **Plain-text local passcodes:** `LocalAuthRepository` stores passcodes as plain text in `SharedPreferences` for coursework simplicity. A production app should store salted cryptographic hashes or use platform secure storage / a dedicated auth service.
- **Debug signing for Android release builds:** `android/app/build.gradle` signs `release` builds with the debug key so APK builds work out of the box for coursework testing; publishing to an app store requires a proper release keystore.

## Project Structure
```text
lib/
├── main.dart
├── app.dart
├── blocs/
│   ├── cart_cubit.dart
│   └── cart_state.dart
├── components/
│   ├── amaoba_paint.dart
│   ├── app_scaffold.dart
│   ├── foda_button.dart
│   └── oval_paint.dart
├── constant/
│   └── image_path.dart
├── models/
│   ├── cart_item.dart
│   ├── food_item.dart
│   └── user.dart
├── repositories/
│   ├── auth_repository.dart
│   ├── food_repository.dart
│   ├── local_auth_repository.dart
│   └── mock_food_repository.dart
├── themes/
│   └── app_theme.dart
└── views/
    ├── cart_screen.dart
    ├── food_catalog_screen.dart
    └── welcome_screen.dart
```
