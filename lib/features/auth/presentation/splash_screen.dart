import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_state_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _logoScale;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;
  late Animation<double> _bgZoom;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoScale = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.05, 0.7, curve: Curves.easeOutBack),
    );

    _fadeIn = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 0.95, curve: Curves.easeOut),
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.2, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _bgZoom = Tween<double>(begin: 1.08, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animController.forward();

    // Auto-advance smoothly if the user doesn't tap Get Started first
    _timer = Timer(const Duration(milliseconds: 3500), _proceedNext);
  }

  void _proceedNext() {
    _timer?.cancel();
    if (!mounted) return;
    final auth = ref.read(authStateProvider);
    if (auth.isAuthenticated) {
      context.go('/explore');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF06341C),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Floodlit night turf hero photo on top half with subtle zoom
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: screenHeight * 0.58,
              child: ClipRect(
                child: ScaleTransition(
                  scale: _bgZoom,
                  child: Opacity(
                    opacity: 0.55,
                    child: Image.asset(
                      'assets/images/turfs/local_football_turf_match.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ),
            ),

            // 2. Top status-bar scrim & seamless stadium-green fade into lower canvas
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.18, 0.38, 0.54, 0.72, 1.0],
                    colors: [
                      const Color(0xFF042614).withValues(alpha: 0.45),
                      const Color(0xFF073B20).withValues(alpha: 0.25),
                      const Color(0xFF073B20).withValues(alpha: 0.65),
                      const Color(0xFF073E21).withValues(alpha: 0.96),
                      const Color(0xFF06341C),
                      const Color(0xFF042614),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Subtle pitch geometry lines in the lower emerald area
            Positioned.fill(
              child: CustomPaint(
                painter: _SubtlePitchLinesPainter(),
              ),
            ),

            // 4. Foreground Content
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
                child: Column(
                  children: [
                    // Top location status pill
                    FadeTransition(
                      opacity: _fadeIn,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.38),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFD4F833),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                'SYLHET • LIVE TURF BOOKING',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const Spacer(flex: 6),

                    // Brand Emblem with Soft Lime Aura
                    ScaleTransition(
                      scale: _logoScale,
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFE6FF5E),
                              Color(0xFFD4F833),
                              Color(0xFFB5E61D),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD4F833)
                                  .withValues(alpha: 0.38),
                              blurRadius: 34,
                              spreadRadius: 2,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF0A4D2A)
                                      .withValues(alpha: 0.18),
                                  width: 1.8,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.sports_soccer_rounded,
                              size: 48,
                              color: Color(0xFF094726),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Wordmark, Verified Pill & Value Highlights
                    FadeTransition(
                      opacity: _fadeIn,
                      child: SlideTransition(
                        position: _slideUp,
                        child: Column(
                          children: [
                            Text(
                              'KickShot',
                              style: GoogleFonts.outfit(
                                fontSize: 44,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.8,
                                height: 1.05,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D5931)
                                    .withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFD4F833)
                                      .withValues(alpha: 0.45),
                                  width: 1,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 14,
                                    color: Color(0xFFD4F833),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'SYLHET TURF NETWORK',
                                    style: TextStyle(
                                      color: Color(0xFFD4F833),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Discover floodlit pitches, lock slots live,\nand split payments with your squad.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                color: const Color(0xFFD7EDE0),
                                height: 1.5,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Compact Feature Highlights Row
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _FeatureChip(
                                  icon: Icons.stadium_rounded,
                                  label: '28 Turfs',
                                ),
                                SizedBox(width: 8),
                                _FeatureChip(
                                  icon: Icons.bolt_rounded,
                                  label: 'Live Slots',
                                ),
                                SizedBox(width: 8),
                                _FeatureChip(
                                  icon: Icons.groups_rounded,
                                  label: 'Squad Split',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Bottom CTA & Footer
                    FadeTransition(
                      opacity: _fadeIn,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFD4F833)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _proceedNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4F833),
                                foregroundColor: const Color(0xFF073B20),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Get Started',
                                    style: GoogleFonts.outfit(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF073B20),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 20,
                                    color: Color(0xFF073B20),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Sylhet, Bangladesh • v1.0.0',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white.withValues(alpha: 0.48),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: const Color(0xFFD4F833),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtlePitchLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.5, size.height * 0.64);

    // Subtle pitch center circle behind brand wordmark
    canvas.drawCircle(center, size.width * 0.34, linePaint);

    // Subtle horizontal pitch line
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      linePaint,
    );

    // Ambient radial emerald glow behind the brand icon
    final glowRect = Rect.fromCircle(
      center: Offset(size.width * 0.5, size.height * 0.52),
      radius: size.width * 0.45,
    );
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF19874B).withValues(alpha: 0.32),
          Colors.transparent,
        ],
      ).createShader(glowRect);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.52),
      size.width * 0.45,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
