# KickShot — Indoor Sports & Turf Booking App (Flutter)

KickShot is a full-stack Flutter mobile application enabling sports enthusiasts in Sylhet to discover indoor turfs, check real-time slot availability, prevent double-booking via Cloud Firestore transactions, and manage turf operations across **Player** and **Admin (Turf Owner)** roles.

---

## 🎥 Demo Video
- **Phase 1 App Walkthrough:** [Watch Demo Video (Google Drive)](https://drive.google.com/file/d/1ckHcbuh5yyTxmvxERBwyQwOI4T9UfdSN/view?usp=sharing)

---

## 🚀 Project Phases Completed (Phases 1 – 3)

### Phase 1 · Setup, Architecture & UI Flows
- **Architecture:** Clean, feature-first structure with **Flutter Riverpod** state management and **GoRouter** navigation under a persistent responsive `AppShell`.
- **28 Sylhet Venues:** Ground directory across Central, East, North, West, South Surma, and Outer Sylhet with authentic hourly pricing, hours, and amenity tags.
- **Strict Sport-Specific Photography:** Dedicated asset galleries for **Football & Futsal**, **Box Cricket**, and **Badminton** (`assets/images/turfs/`).

### Phase 2 · Firebase Authentication & Cloud Firestore
- **Firebase Auth (`firebase_auth`):** Real Player & Turf Owner registration, login, and logout with roles (`player` / `turfOwner`), zones, and primary sport persisted in Firestore `users/{uid}`.
- **Live Cloud Firestore (`cloud_firestore`):**
  - `turfs` collection auto-seeded on startup (`seedTurfsIfEmpty`) and streamed live (`watchTurfs`).
  - **Double-Booking Prevention:** Atomic Firestore transactions on `bookings` and `slot_locks` (`createBookingWithLock` & `cancelBooking`) prevent two players from booking the same turf, date, and slot.
  - **Admin CRUD & Live Stats:** **Add New Ground** form (`saveTurf`), **Registered Accounts** live count, **Revenue & Payments** breakdown (`Paid Online` vs `Due at Venue`), and slot **Block/Unblock** management.
  - **Two-Way Notifications:** Admin **Booking Alerts** bell (`🔔`) triggered on bookings + Player **New Grounds & Alerts** bell (`🔔`) triggered when Admins add new venues.

### Phase 3 · Polish, Dynamic Ticket & Automated Testing
- **Retro Pixel Admission Ticket:** Custom scalloped, perforated stadium ticket (`PixelAdmissionTicket`) triggered by tapping the QR code on the Digital Match Pass—dynamically adapting pixel artwork, colors, crest, QR + 1D barcode, and rules per sport & booking, with pinch-to-zoom and **Rotate Fullscreen** gate view.
- **Squad Match Ecosystem Sync:** One-tap **"Find Players (Post to Squad Match)"** on the Digital Match Pass publishes booked slots straight to **Squad Match** and Firestore `squad_matches`.
- **Automated Tests:** Unit & widget tests in `test/widget_test.dart` (`flutter test`).

---

## 📱 Key Screens
1. **Splash & Authentication:** Blended stadium splash, Role-Based Login & Registration, Guest access.
2. **Explore / Home:** Live search, Sport & Zone filters, Favorites, Profile & Settings sheet, Player New-Ground Notification Bell.
3. **Turf Details & Checkout:** Swipeable venue photo gallery, dynamic `60 / 90 / 120 min` slot selection, Google Maps turn-by-turn **Directions**, and Checkout bottom sheet (`bKash`, `Nagad`, `Rocket`, `Venue Desk`).
4. **Digital Match Pass & Pixel Admission Ticket:** Payment method & timestamp, WhatsApp Squad Call-up, QR-triggered Pixel Admission Ticket.
5. **My Bookings:** Persistent Upcoming & Past booking history with real venue thumbnails and instant cancellation.
6. **Interactive Turf Map & Squad Matchmaking:** Map pins across Sylhet and live player recruitment cards.
7. **Admin Dashboard:** Ground selector, Notification Bell (`🔔`), Registered Accounts count, Revenue & Payments, Add Ground dialog, and tappable Slot Control cards.

---

## 🛠️ Setup & Running Locally

### Prerequisites
- Flutter SDK (3.24+ recommended)
- Android Studio / VS Code
- Connected Android/iOS device or emulator
- Firebase project configured with `android/app/google-services.json` (Email/Password Auth + Cloud Firestore enabled)

### Installation & Testing
```bash
# Clone the repository
git clone https://github.com/oli4202/Kickshot-flutter.git

# Navigate to project directory
cd Kickshot-flutter

# Install dependencies
flutter pub get

# Run unit & widget tests
flutter test

# Run on connected device
flutter run
```
