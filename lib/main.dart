import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/ground_provider.dart';
import 'screens/admin/admin_add_ground_screen.dart';
import 'screens/admin/admin_bookings_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_main_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/player/booking_confirmed_screen.dart';
import 'screens/player/booking_form_screen.dart';
import 'screens/player/ground_details_screen.dart';
import 'screens/player/my_bookings_screen.dart';
import 'screens/player/player_main_screen.dart';
import 'screens/player/profile_screen.dart';
import 'screens/player/slot_selection_screen.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KickShotApp());
}

class KickShotApp extends StatelessWidget {
  const KickShotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GroundProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
      ],
      child: MaterialApp(
        title: 'KickShot',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (context) => const SplashScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.signup: (context) => const SignupScreen(),
          AppRoutes.playerMain: (context) => const PlayerMainScreen(),
          AppRoutes.groundDetails: (context) => const GroundDetailsScreen(),
          AppRoutes.slotSelection: (context) => const SlotSelectionScreen(),
          AppRoutes.bookingForm: (context) => const BookingFormScreen(),
          AppRoutes.bookingConfirmed: (context) => const BookingConfirmedScreen(),
          AppRoutes.myBookings: (context) => const MyBookingsScreen(showBackButton: true),
          AppRoutes.profile: (context) => const ProfileScreen(),
          AppRoutes.adminMain: (context) => const AdminMainScreen(),
          AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
          AppRoutes.adminAddGround: (context) => const AdminAddGroundScreen(),
          AppRoutes.adminBookings: (context) => const AdminBookingsScreen(showBackButton: true),
        },
      ),
    );
  }
}
