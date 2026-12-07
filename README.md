<p align="center">
  <img src="poster.png" alt="EcoPick Rwanda poster" width="100%">
</p>

# EcoPick Rwanda

A mobile app for households in Kigali to see pickup days, track the collection truck, report missed pickups, book special collections and pay for the service.

## Demo

[Watch the demo on this link ]: https://youtu.be/D47rfCmXQE4?si=qTUyfhhbvc4VYbyQ


## Features

- Create an account with name, email, phone and password
- One login page: email and password, or a phone code (OTP)
- Stays signed in when the phone is offline
- Pickup days for each collection company (Agruni Ltd, COPED Rwanda, Baheza)
- Calendar with month navigation. Past days cannot be selected
- Umuganda notice, shown only when Umuganda is close
- Google Map with your position and the truck
- Report a missed pickup (free) and request extra sacks
- Special pickup for unexpected waste: choose a day, waste type and reason (2,000 RWF)
- Pay with MTN or Airtel Mobile Money and keep the receipt
- Light and dark mode
- Requests made offline are sent when the phone reconnects

## Screenshots

<img src="screenshots/login.jpeg" width="220"> <img src="screenshots/register.jpeg" width="220">

<img src="screenshots/home.jpeg" width="220"> <img src="screenshots/calendar.jpeg" width="220">

<img src="screenshots/report.jpeg" width="220">

<img src="screenshots/billing.jpeg" width="220"> <img src="screenshots/profile.jpeg" width="220">

## How it is built

| Part | Choice |
| --- | --- |
| Framework | Flutter, Dart |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| State management | Riverpod |
| Navigation | go_router |
| Maps and location | google_maps_flutter, geolocator |
| Local storage | shared_preferences |
| Documents | pdf, printing |
| Payments | MTN and Airtel Mobile Money |

### Folder structure

```
lib/
├── main.dart
├── core/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    ├── auth/
    ├── onboarding/
    ├── home/
    └── scheduler/
        ├── data/
        ├── domain/models/
        └── presentation/
```

Screens are in `presentation`, providers and repositories in `data`, and models in `domain`.

### Firestore

| Path | Content |
| --- | --- |
| `users/{uid}` | Profile, address, collection company |
| `users/{uid}/reports` | Missed pickup reports |
| `users/{uid}/sacks` | Extra sack requests |
| `users/{uid}/specialPickups` | Special pickups |
| `users/{uid}/payments` | Payment receipts |
| `trucks/{company}` | `lat`, `lng`, `updatedAt` |

## Run it yourself

You need Flutter, the Android SDK, a Firebase project and a Google Maps key.

```bash
git clone REPO_URL
cd REPO_NAME
flutter pub get
```

**Firebase**

1. Create a Firebase project and add an Android app with the package name `com.example.wastepickup`.
2. Enable Email/Password and Phone sign-in, and create a Firestore database.
3. Add your SHA-1 and SHA-256 (run `gradlew signingReport` inside `android`).
4. Put `google-services.json` in `android/app/`.
5. Firestore rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
    match /trucks/{id} {
      allow read: if request.auth != null;
    }
  }
}
```

**Google Maps**

Enable Maps SDK for Android, then add your key to `android/local.properties`:

```
MAPS_API_KEY=your_key
```

**Truck position**

Create `trucks/Agruni Ltd` in Firestore with `lat`, `lng` (numbers) and `updatedAt` (timestamp). Change the numbers and the truck moves on the map.

**Run and build**

```bash
flutter run
flutter build apk --release
```

The APK is at `build/app/outputs/flutter-apk/app-release.apk`.

## Author

Full name: Ingabire Nzarmba Ritha
Student ID: 25918
