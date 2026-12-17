# TravelBook

**TravelBook** is a hotel discovery and booking app built with Flutter.
You can create an account, search and filter hotels, look at photos and rooms,
save favorites, make and cancel bookings, and browse travel products
loaded from a REST API.

> Student project, Narxoz University.
> Bookings are demo reservations: no payment is taken and no hotel is contacted.
> Accounts are stored only on the device (local demo login, no server).

## Screenshots

| Welcome | Home | Hotel details | Booking |
|---|---|---|---|
| ![Welcome](docs/screenshots/01_welcome.jpg) | ![Home](docs/screenshots/02_home.jpg) | ![Hotel details](docs/screenshots/03_hotel_details.jpg) | ![Booking](docs/screenshots/04_booking.jpg) |

| Register | My bookings | Profile (dark theme) | Travel essentials |
|---|---|---|---|
| ![Register](docs/screenshots/05_register.jpg) | ![My bookings](docs/screenshots/06_bookings.jpg) | ![Profile](docs/screenshots/07_profile_dark.jpg) | ![Travel essentials](docs/screenshots/08_travel_essentials.jpg) |

## Features

- **Accounts**: registration and login with form validation. Passwords are
  not stored: only a PBKDF2 hash with a random salt, in secure storage.
  The session is restored after the app is restarted.
- **Separate data for each account**: favorites, bookings and booking PIN.
- **Home**: hotel categories, popular cities, recommended hotels and a
  *Travel essentials* banner.
- **Explore**: search with debounce, filters (price, city, category,
  amenities) and sorting by price.
- **Hotel details**: photo carousel with a Hero animation, amenities, rooms.
- **Booking**: room type, dates, guests, contact details, price with 12% tax,
  optional PIN confirmation.
- **My bookings**: upcoming and past stays, booking details, cancellation.
- **Favorites**: add with a heart, remove by swiping (with Undo).
- **Profile**: edit name, dark mode, booking PIN, log out.
- **Prices in tenge (₸)**. Two hotels have a discount (−10% and −20%).
- **Travel essentials**: products from the DummyJSON REST API with
  Loading → Success → Error and a Retry button, pull-to-refresh.
- **Deep links**: `travelbook://hotel/12` and `narxoz://store/product/12`.

## Dependencies

| Package | Version | Used for |
|---|---|---|
| `material_ui` | ^1.14.0 | Material 3 widgets |
| `provider` | ^6.1.6 | State management (`ChangeNotifier`) |
| `go_router` | ^18.2.1 | Navigation, bottom tabs, deep links |
| `http` | ^1.7.0 | REST API requests |
| `path_provider` | ^2.1.6 | Folder for local JSON files |
| `flutter_secure_storage` | ^11.2.0 | Encrypted storage for password hashes and PINs |
| `cryptography` | ^2.9.0 | PBKDF2 password hashing |
| `intl` | ^0.20.3 | Date and price formatting |
| `flutter_native_splash` (dev) | ^2.4.8 | Splash screen |
| `flutter_launcher_icons` (dev) | ^0.14.4 | App icon |
| `flutter_lints` (dev) | ^6.0.0 | Code style checks |

## Project structure

```
lib/
├── main.dart       # loads theme and session from disk, then runApp()
├── app.dart        # providers and MaterialApp.router
├── data/           # hotels.json: local hotel catalog
├── models/         # Hotel, Booking, User, Product
├── providers/      # auth, hotels, favorites, bookings, theme, products
├── services/       # JSON storage, accounts, REST API, secure PIN
├── screens/        # one file per screen
├── widgets/        # reusable widgets
└── utils/          # theme, colors, router, validators, constants
```

## Local storage

Data is saved as JSON files in the app documents folder, so it survives
closing and reopening the app:

- `settings.json`: light / dark theme (loaded before `runApp()`)
- `session.json`: the logged-in account
- `accounts.json`: accounts without passwords
- `users/<id>/favorites.json` and `users/<id>/bookings.json`

## REST API

[DummyJSON](https://dummyjson.com/docs/products) (demo data):
`GET /products/category/{category}` and `GET /products/{id}`.

## How to run

Requirements: Flutter 3.47 or newer, Android Studio, an Android emulator.

```bash
git clone https://github.com/d175f/IOS-Project.git
cd IOS-Project
flutter pub get
flutter run
```

Test the deep links on a running emulator:

```bash
adb shell am start -a android.intent.action.VIEW -d "travelbook://hotel/12"
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/12"
```

## Credits

Hotel and city photos: [Unsplash](https://unsplash.com).
Products: [DummyJSON](https://dummyjson.com).
