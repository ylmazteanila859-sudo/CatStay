# CatStay – Boarding House Finder (CatSU Virac)

Flutter + Firebase starter. You own all of this code: open the folder in VS Code or Android Studio and edit freely.

## 1. Set up (one time)

1. Install Flutter (https://docs.flutter.dev/get-started/install) and run `flutter doctor`.
2. In this folder, generate the Android / iOS / web / desktop folders:
   ```
   flutter create --org com.catstay --project-name catstay .
   ```
   Your `lib/` and `pubspec.yaml` stay. If `test/widget_test.dart` shows errors, delete that file.
3. Android: open `android/app/build.gradle` (or `build.gradle.kts`) and set `minSdk` to 23.
   iOS: in `ios/Podfile`, set `platform :ios, '13.0'`.
4. Install packages: `flutter pub get`

## 2. Connect Firebase

1. Create a project at https://console.firebase.google.com
2. Turn on: **Authentication → Email/Password**, **Firestore Database**, **Storage**.
3. Install the tools and link the app (this replaces `lib/firebase_options.dart`):
   ```
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure
   ```
4. Publish the security rules: `firebase deploy --only firestore:rules,storage`
5. Run: `flutter run`  (pick a phone, emulator, Chrome or desktop)

## 3. Create the first admin

Admins cannot sign up in the app. Sign up normally, then in the Firebase console open
Firestore → `users` → your document and change `role` to `admin`. Restart the app.
Use the admin screens to approve owners and listings.

## 4. Push notifications

Notifications are sent by Cloud Functions in `functions/`. Needs the Blaze plan:
```
cd functions && npm install && cd ..
firebase deploy --only functions
```

## Where things are

| Folder | What it does |
|---|---|
| `lib/main.dart` | Starts Firebase, picks guest / student / owner / admin screen |
| `lib/core/` | Colors and fonts (`theme.dart`), CatSU location and travel times (`geo.dart`), shared widgets |
| `lib/models.dart` | Data classes (listing, reservation, user, conversation) |
| `lib/services/` | All Firebase calls |
| `lib/screens/student/` | Explore, map, listing detail |
| `lib/screens/owner/` | Owner listings and the listing form |
| `lib/screens/admin/` | Dashboard, users, listing approval, announcements |
| `lib/screens/shared/` | Reservations and messaging |

## Things to adjust

* `lib/core/geo.dart`: confirm the CatSU coordinates, service radius and travel speeds.
* `lib/core/theme.dart`: colors and fonts.
* Room types, amenities and gender options: top of `lib/models.dart`.

## Not built yet

Reporting and blocking users, saved listings with price-change alerts, new-listing-near-campus alerts,
offline map tiles, and automated tests.
