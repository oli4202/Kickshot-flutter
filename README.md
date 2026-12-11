<div align="center">

# ⚽ KickShot — Indoor Sports & Turf Booking App

**Discover Floodlit Pitches · Live Slot Locking · Retro Match Passes · Sylhet Turf Network**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-0E6838?style=for-the-badge)
![Firebase](https://img.shields.io/badge/Backend-Firebase%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Status](https://img.shields.io/badge/Status-Finalized%20(2%20Phases)-16A34A?style=for-the-badge)

</div>

---

## 🎥 Demo Videos
- **🎬 Final Complete App Demo Video (Phase 2 / Final):** [Watch Final Walkthrough (Google Drive)](https://drive.google.com/file/d/1gu-uzgQ7pWBYMo5euqhZEXzZQLxcB0wy/view?usp=sharing)
- **📹 Phase 1 UI & Navigation Demo Video:** [Watch Phase 1 Walkthrough (Google Drive)](https://drive.google.com/file/d/1ckHcbuh5yyTxmvxERBwyQwOI4T9UfdSN/view?usp=sharing)

---

## 📌 Project Overview

**KickShot** is a full-stack Flutter mobile application built for players and turf managers across Sylhet. It eliminates manual phone calls and double-booking conflicts by providing live venue discovery across **Football & Futsal**, **Box Cricket**, and **Badminton**, real-time slot availability, atomic Cloud Firestore slot locking, digital QR admission tickets, squad matchmaking, and a dedicated Admin Dashboard.

---

## 🏁 Completed Project Phases (Consolidated 2-Phase Delivery)

### Phase 1 · Setup, Architecture & Core UI Flows
- **Feature-First Architecture:** Clean separation of presentation, Riverpod providers, models, and repositories under a persistent responsive `AppShell`.
- **Navigation (`go_router`):** Deep-linkable named routes across Splash, Auth, Explore, Turf Map, Squad Match, Bookings, Digital Match Pass, and Admin Dashboard.
- **28 Sylhet Venues:** Real ground directory across **Central, East, North, West, South Surma, and Outer Sylhet** with authentic day/night pricing, dimensions, surfaces, and amenity tags.
- **Sport-Specific Photography:** Strict venue-to-sport image isolation across Football, Box Cricket, and Badminton (`assets/images/turfs/`) with swipeable fullscreen photo galleries.

### Phase 2 (Final) · Firebase Integration, Live Sync, Polish & Testing
- **Firebase Authentication (`firebase_auth`):** Real Player & Turf Owner registration, login, and sign-out with user profiles, roles (`player` / `turfOwner`), zones, and primary sports saved in Cloud Firestore `users/{uid}` (with safe network timeouts).
- **Cloud Firestore & Double-Booking Prevention (`cloud_firestore`):**
  - Auto-seeded `turfs` collection (`seedTurfsIfEmpty`) + live `watchTurfs()` stream.
  - Atomic `runTransaction` writes on `bookings` and `slot_locks` (`createBookingWithLock` & `cancelBooking`) preventing duplicate reservations on the same ground, date, and slot.
  - Persistent per-user booking history (`watchUserBookings`) synced across logouts.
- **Retro Pixel Admission Ticket (`PixelAdmissionTicket`):** Scalloped, perforated stadium pass opened by tapping the QR code on the Digital Match Pass—dynamically adapting artwork, colors, crest, QR + 1D barcode, and footwear rules per sport & booking, with pinch-to-zoom and **Rotate Fullscreen** gate view.
- **Dynamic Slot Durations & Maps:** `60 / 90 / 120 min` duration selector scaling time ranges & pricing, interactive **Turf Map**, and Google Maps turn-by-turn **Directions**.
- **Squad Match Ecosystem Sync:** One-tap **"Find Players (Post to Squad Match)"** on the Digital Match Pass publishes booked slots straight to **Squad Match** and Firestore `squad_matches`.
- **Admin Dashboard & Two-Way Notifications:**
  - **Add New Ground** form (`saveTurf`) creating live venues with zone-accurate coordinates and broadcasting alerts to Player Home (`🔔`).
  - **Admin Booking Alerts** bell (`🔔`) notifying managers of newly booked grounds & slots, tapping opens that venue directly.
  - Live **Registered Accounts** count, **Revenue & Payments** breakdown (`Paid Online` vs `Due at Venue`), and tappable **Slot Control** (`Block / Unblock`).
- **Automated Verification:** Unit & widget tests in `test/widget_test.dart` (`flutter test`).

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart) |
| **State Management** | Flutter Riverpod (`flutter_riverpod`) |
| **Navigation** | GoRouter (`go_router`) |
| **Authentication** | Firebase Auth (`firebase_auth`) |
| **Database** | Cloud Firestore (`cloud_firestore`) |
| **Maps & Links** | `flutter_map`, `latlong2`, `url_launcher` |
| **Ticketing & Fonts** | `qr_flutter`, `google_fonts`, `intl` |

---

## 📱 Setup & Running Locally

### Prerequisites
- Flutter SDK (`3.24+` recommended)
- Android Studio / VS Code & connected Android/iOS device or emulator
- Firebase project configured with `android/app/google-services.json` (Email/Password Auth & Cloud Firestore enabled)

```bash
# 1. Clone the repository
git clone https://github.com/oli4202/Kickshot-flutter.git
cd Kickshot-flutter

# 2. Install dependencies
flutter pub get

# 3. Run automated unit & widget tests
flutter test

# 4. Run on connected device
flutter run
```
