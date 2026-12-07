# Hyper Shop

Hyper Shop is a Flutter and Dart semester project for browsing and ordering technology products. Customers use the catalog, cart, payment screen, and profile. Administrators use the product and order management tabs.

## Run the app

From the project folder, run these commands with the Flutter SDK installed.

```sh
flutter pub get
flutter run
```

Without API configuration, the app opens to the login screen and you can open registration. Submitting either form shows an API unavailable message. Catalog, cart, profile, orders, and admin actions require a working API and a signed-in account.

When the Express API is available, supply its base URL including any route prefix. The following example assumes the local API is running on the same computer as Chrome.

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api
```

On a phone or emulator, use a URL reachable from that device. Use HTTPS for deployed environments. For Flutter web, allow the frontend origin and its JSON and Authorization headers in the Express CORS configuration. Restart Flutter with the new definition whenever the URL changes.

## Project structure

```text
lib/
  config/             API base URL, timeout, and provisional route paths
  models/             Dart models for API requests and responses
  services/           Shared HTTP client and five feature API services
  controllers/        GetX state for auth, catalog, cart, profile, and orders
  screens/
    auth/             Login and registration
    customer/         Catalog, product details, cart, checkout, and profile
    admin/            Dashboard, product forms, and order management
  widgets/            Shared fields, cart badge, product images, and feedback
  main.dart           App entry point and GetX registration
images/               Original bundled product artwork
test/                 API client and widget tests
```

A screen calls a GetX controller. The controller calls a feature service, and the service sends JSON over HTTP through `ApiClient`. The controller renders the server's response through reactive state. The client applies timeouts, attaches the bearer token to protected requests, and converts network, HTTP, and response errors into messages the UI can display.

Login selects the customer or administrator flow from the returned role. The token and session data live in memory. Logout returns to login, disposes the feature controllers, and attempts to revoke the token on the server. A protected request that receives a current-session `401` also signs the user out. Express must authorize each protected request using the token and enforce role and resource ownership.

## Connect an Express backend

[BACKEND_INTEGRATION.md](BACKEND_INTEGRATION.md) describes the proposed endpoints and JSON fields. Update route paths in `lib/config/api_config.dart`, request bodies in `lib/services/`, and response parsing in `lib/models/` when the team agrees on the contract.

The planned stack is Node.js, Express.js, TypeScript, and `mysql2`. Flutter talks only to Express over HTTP. The Express server will connect to MySQL, which the team can initially manage with XAMPP and phpMyAdmin and later host on Aiven. DBeaver is for database management, Postman is for API testing, and Vercel is the planned API deployment target.

The backend still needs authentication, role and ownership checks, catalog management and search, cart and pricing, profile and address updates, and order processing. The payment fields are read-only until a payment provider is integrated. The future provider flow supplies a token for checkout.

## Verify locally

```sh
dart format lib test
flutter analyze
flutter test
flutter build web
```
