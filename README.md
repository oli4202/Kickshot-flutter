# KickShot — Indoor Sports & Turf Booking App (Flutter)

KickShot is a cross-platform mobile application developed with Flutter that enables sports enthusiasts in Sylhet to discover indoor turfs, verify real-time slot availability, and seamlessly book playing time.

---

## 🎥 Phase 1 Demo Video
- **Video Walkthrough:** [Watch Phase 1 App Demo Video (3 Min)]([https://drive.google.com/drive/u/3/home](https://drive.google.com/file/d/1ckHcbuh5yyTxmvxERBwyQwOI4T9UfdSN/view?usp=sharing))

---

## 📌 Phase 1 Highlights & Architecture
- **State Management:** Riverpod (`flutter_riverpod`) with clean separation of UI, state, and repository layers.
- **Navigation:** Deep-linkable named routes using GoRouter with an interactive persistent bottom navigation App Shell.
- **Role-Based Architecture:** Seamless switching between **Player** mode (browse, filter, book, matchmaking) and **Turf Owner / Admin** mode (manage grounds, bookings dashboard).
- **28 Sylhet Venues:** Real-world ground directory across Sylhet zones (Central, East, North, West, South Surma, Outer Sylhet) with authentic hourly pricing, hours, and amenity tags.
- **Strict Sport-Specific Discipline:**
  - ⚽ **Football & Futsal:** Dedicated pitches with authentic local match action and caged turf visuals.
  - 🏏 **Box Cricket:** Enclosed caged pitches with bowling creases, stumps, and floodlight setups.
  - 🏸 **Badminton:** BWF tournament-grade indoor PVC Taraflex courts with anti-glare lighting and nets.

---

## 📱 Implemented Screens & Flows
1. **Splash Screen:** Animated brand launch.
2. **Authentication & Role Toggle:** Login and Signup with direct Player / Turf Owner switching.
3. **Explore / Ground List:**
   - Real-time search by turf name, area, or road.
   - Horizontal Sport Category bar (All Sports, Football & Futsal, Box Cricket, Badminton).
   - Sylhet Zone chips (Central, East, North, West, South Surma).
   - Facility filter toggles (24/7 Access, FIFA-Grade Turf, Female-Friendly Hours).
   - Favorites bookmarking.
4. **Turf Details Screen:**
   - Cinematic photo carousel with real venue photography.
   - Interactive facility badges, pricing, and operating hours.
   - Interactive calendar date picker.
   - Real-time slot availability grid with morning, afternoon, and prime evening/night pricing.
5. **Instant Checkout:** Bottom-sheet checkout modal calculating pricing, peak charges, and confirmation.
6. **My Bookings & Digital Pass:** Tabbed booking history (Upcoming & Completed) with unique QR code verification tickets.
7. **Squad Matchmaking Screen:** Connect with local players by match format (5v5, 6v6, 7v7), skill level, and schedule.
8. **Interactive Turf Map:** Full map overview of Sylhet showing turf locations and quick details.
9. **Admin Dashboard:** Turf owner statistics, revenue tracking, and booking status controls.

---

## 🛠️ Setup & Running Locally

### Prerequisites
- Flutter SDK (3.24+ recommended)
- Android Studio / VS Code
- Connected Android/iOS device or emulator

### Installation
```bash
# Clone the repository
git clone https://github.com/oli4202/Kickshot-flutter.git

# Navigate to project directory
cd Kickshot-flutter

# Install dependencies
flutter pub get

# Run on connected device
flutter run
```
