import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firebase_service.dart';
import '../../explore/providers/explore_providers.dart';

class UserAccount {
  final String id;
  final String name;
  final String phone;
  final String email;
  final AppRole role;
  final String sylhetZone;
  final String primarySport;

  const UserAccount({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    this.sylhetZone = 'Shahjalal Uposhohor',
    this.primarySport = 'Football',
  });
}

class AuthState {
  final bool isAuthenticated;
  final bool isGuest;
  final UserAccount? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    required this.isAuthenticated,
    this.isGuest = false,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  factory AuthState.initial() => const AuthState(
        isAuthenticated: false,
        isGuest: false,
        user: null,
      );

  factory AuthState.guest() => const AuthState(
        isAuthenticated: true,
        isGuest: true,
        user: UserAccount(
          id: 'guest_user',
          name: 'Guest Player',
          phone: '+880 1700 000000',
          email: 'guest@kickshot.bd',
          role: AppRole.player,
          sylhetZone: 'Zindabazar',
          primarySport: 'Football',
        ),
      );

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isGuest,
    UserAccount? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthState.initial());

  Future<bool> login({
    required String phoneOrEmail,
    required String password,
    required AppRole role,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (password.length < 6 && FirebaseService.isInitialized) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Password must be at least 6 characters long.',
      );
      return false;
    } else if (password.length < 4) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Password must be at least 4 characters long.',
      );
      return false;
    }

    if (FirebaseService.isInitialized) {
      try {
        final email = phoneOrEmail.contains('@')
            ? phoneOrEmail.trim()
            : '${phoneOrEmail.replaceAll(RegExp(r'[^0-9]'), '')}@kickshot.bd';

        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final uid = cred.user!.uid;

        Map<String, dynamic>? data;
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get()
              .timeout(const Duration(seconds: 5));
          data = doc.data();
        } catch (_) {
          data = null;
        }
        final storedRole = data?['role'] == 'turfOwner'
            ? AppRole.turfOwner
            : AppRole.player;
        final effectiveRole =
            data != null ? storedRole : role;

        final user = UserAccount(
          id: uid,
          name: (data?['name'] as String?) ??
              (effectiveRole == AppRole.turfOwner
                  ? 'Ground Manager'
                  : 'KickShot Player'),
          phone: (data?['phone'] as String?) ?? phoneOrEmail,
          email: (data?['email'] as String?) ?? email,
          role: effectiveRole,
          sylhetZone: (data?['sylhetZone'] as String?) ?? 'Zindabazar',
          primarySport: (data?['primarySport'] as String?) ?? 'Football',
        );

        _ref.read(userRoleProvider.notifier).state = effectiveRole;
        state = AuthState(
          isAuthenticated: true,
          isGuest: false,
          user: user,
          isLoading: false,
        );
        return true;
      } on FirebaseAuthException catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: e.message ?? 'Authentication failed.',
        );
        return false;
      } catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Login error: $e',
        );
        return false;
      }
    }

    await Future.delayed(const Duration(milliseconds: 600));

    final isManager = role == AppRole.turfOwner ||
        phoneOrEmail.toLowerCase().contains('admin') ||
        phoneOrEmail.toLowerCase().contains('owner');

    final effectiveRole = isManager ? AppRole.turfOwner : AppRole.player;

    final user = UserAccount(
      id: isManager ? 'manager_sylhet_1' : 'player_sylhet_1',
      name: isManager ? 'Ground Manager (Goal Arena)' : 'Tanvir Hossain',
      phone: phoneOrEmail.contains('@') ? '+880 1711-234567' : phoneOrEmail,
      email: phoneOrEmail.contains('@') ? phoneOrEmail : 'tanvir@kickshot.bd',
      role: effectiveRole,
      sylhetZone: isManager ? 'Kumarpara' : 'Shahjalal Uposhohor',
      primarySport: 'Football',
    );

    // Sync global role provider
    _ref.read(userRoleProvider.notifier).state = effectiveRole;

    state = AuthState(
      isAuthenticated: true,
      isGuest: false,
      user: user,
      isLoading: false,
    );
    return true;
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
    required String sylhetZone,
    required String primarySport,
    required AppRole role,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (name.trim().isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter your full name.',
      );
      return false;
    }

    if (phone.trim().length < 8) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter a valid phone number.',
      );
      return false;
    }

    final generatedEmail =
        '${phone.replaceAll(RegExp(r'[^0-9]'), '')}@kickshot.bd';

    if (FirebaseService.isInitialized) {
      try {
        final cred =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: generatedEmail,
          password: password,
        );
        final uid = cred.user!.uid;

        final user = UserAccount(
          id: uid,
          name: name.trim(),
          phone: phone.trim(),
          email: generatedEmail,
          role: role,
          sylhetZone: sylhetZone,
          primarySport: primarySport,
        );

        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .set({
            'name': user.name,
            'phone': user.phone,
            'email': user.email,
            'role': role == AppRole.turfOwner ? 'turfOwner' : 'player',
            'sylhetZone': user.sylhetZone,
            'primarySport': user.primarySport,
            'createdAt': FieldValue.serverTimestamp(),
          }).timeout(const Duration(seconds: 5));
        } catch (_) {
          // Continue even if Firestore write times out (e.g. offline/rules)
        }

        _ref.read(userRoleProvider.notifier).state = role;
        state = AuthState(
          isAuthenticated: true,
          isGuest: false,
          user: user,
          isLoading: false,
        );
        return true;
      } on FirebaseAuthException catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: e.message ?? 'Registration failed.',
        );
        return false;
      } catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Registration error: $e',
        );
        return false;
      }
    }

    await Future.delayed(const Duration(milliseconds: 700));

    final user = UserAccount(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      email: '${name.toLowerCase().replaceAll(' ', '')}@kickshot.bd',
      role: role,
      sylhetZone: sylhetZone,
      primarySport: primarySport,
    );

    _ref.read(userRoleProvider.notifier).state = role;

    state = AuthState(
      isAuthenticated: true,
      isGuest: false,
      user: user,
      isLoading: false,
    );
    return true;
  }

  void continueAsGuest() {
    _ref.read(userRoleProvider.notifier).state = AppRole.player;
    state = AuthState.guest();
  }

  Future<void> logout() async {
    if (FirebaseService.isInitialized) {
      await FirebaseAuth.instance.signOut();
    }
    _ref.read(userRoleProvider.notifier).state = AppRole.player;
    state = AuthState.initial();
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

