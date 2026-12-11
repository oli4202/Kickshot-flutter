import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/services/firebase_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/firestore_turf_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  unawaited(FirestoreTurfRepository.seedTurfsIfEmpty());
  runApp(
    const ProviderScope(
      child: SylhetTurfApp(),
    ),
  );
}

class SylhetTurfApp extends StatelessWidget {
  const SylhetTurfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sylhet Turf — Indoor Football & Sports Booking',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
