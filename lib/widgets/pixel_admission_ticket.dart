import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../data/models/booking_model.dart';
import '../data/models/turf_model.dart';

/// Retro 16-bit Pixel-Art Perforated Stadium Admission Ticket
/// Dynamically adapts its artwork, colors, crest, rules, and data fields
/// based on the booked venue, sport (Football / Cricket / Badminton),
/// player name, date, time slot, payment status, and booking ID.
class PixelAdmissionTicket extends StatelessWidget {
  final BookingModel booking;
  final TurfModel? turf;
  final String fallbackPlayerName;

  const PixelAdmissionTicket({
    super.key,
    required this.booking,
    this.turf,
    this.fallbackPlayerName = 'KickShot Player',
  });

  String get _primarySport {
    if (turf != null && turf!.sports.isNotEmpty) {
      return turf!.sports.first;
    }
    final lower = booking.turfName.toLowerCase();
    if (lower.contains('cricket')) return 'Cricket';
    if (lower.contains('badminton') || lower.contains('smash')) {
      return 'Badminton';
    }
    return 'Football';
  }

  _SportTicketTheme get _theme {
    final isCancelled = booking.status.toLowerCase() == 'cancelled';
    switch (_primarySport) {
      case 'Cricket':
        return _SportTicketTheme(
          sport: 'Cricket',
          assetPath: 'assets/images/turfs/ticket_pixel_cricket.jpg',
          paperColor: const Color(0xFFD7F4EB),
          skyColor: const Color(0xFF13263F),
          bodyColor: isCancelled
              ? const Color(0xFF5A2A2E)
              : const Color(0xFF185E4F),
          stubColor: isCancelled
              ? const Color(0xFF6E353A)
              : const Color(0xFF217865),
          frameBorderColor: const Color(0xFF7CCBB8),
          accentGold: const Color(0xFFFFCE5C),
          ribbonSubtitle: 'BOX CRICKET PASS • ADMISSION TICKET',
          stubSubtitle: 'BOX CRICKET ACCESS',
          gateRules: 'TAPE / TENNIS BALL\n• TURF SHOES ONLY',
        );
      case 'Badminton':
        return _SportTicketTheme(
          sport: 'Badminton',
          assetPath: 'assets/images/turfs/ticket_pixel_badminton.jpg',
          paperColor: const Color(0xFFD7F2F4),
          skyColor: const Color(0xFF15293D),
          bodyColor: isCancelled
              ? const Color(0xFF5A2A2E)
              : const Color(0xFF17605A),
          stubColor: isCancelled
              ? const Color(0xFF6E353A)
              : const Color(0xFF207A73),
          frameBorderColor: const Color(0xFF7AC9C4),
          accentGold: const Color(0xFFFFDF6B),
          ribbonSubtitle: 'COURT BOOKING PASS • ADMISSION TICKET',
          stubSubtitle: 'INDOOR COURT ACCESS',
          gateRules: 'NON-MARKING COURT\n• SHOES ONLY',
        );
      default:
        return _SportTicketTheme(
          sport: 'Football',
          assetPath: 'assets/images/turfs/ticket_pixel_bg.jpg',
          paperColor: const Color(0xFFD8F3E4),
          skyColor: const Color(0xFF12283C),
          bodyColor: isCancelled
              ? const Color(0xFF5A2A2E)
              : const Color(0xFF1D6A49),
          stubColor: isCancelled
              ? const Color(0xFF6E353A)
              : const Color(0xFF29805B),
          frameBorderColor: const Color(0xFF7EC9A6),
          accentGold: const Color(0xFFFFD166),
          ribbonSubtitle: 'TURF BOOKING PASS • ADMISSION TICKET',
          stubSubtitle: 'TURF ARENA ACCESS',
          gateRules: 'NO CLEATS ALLOWED\n• TURF SHOES ONLY',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    final isCancelled = booking.status.toLowerCase() == 'cancelled';
    final holderName = booking.playerName.trim().isNotEmpty
        ? booking.playerName.trim()
        : fallbackPlayerName;

    final dateStr = DateFormat('dd MMM yyyy').format(booking.date).toUpperCase();
    final timeStr = booking.timeSlot.toUpperCase();

    final formatStr = _primarySport == 'Badminton'
        ? (booking.playerCount <= 2 ? 'SINGLES' : 'DOUBLES')
        : '${booking.playerCount ~/ 2}V${booking.playerCount ~/ 2}';
    final surfaceStr = (turf?.turfSurface ?? 'FLOODLIT SYNTHETIC TURF').toUpperCase();
    final zoneStr = (turf?.zone ?? 'SYLHET').toUpperCase();

    final statusStr = isCancelled
        ? 'CANCELLED • SLOT RELEASED'
        : booking.isFullPaid
            ? 'CONFIRMED & FULL PAID (${booking.paymentMethod.toUpperCase()} ৳${booking.totalCost})'
            : 'CONFIRMED • PAID ৳${booking.advancePaid} (${booking.paymentMethod.toUpperCase()}) • DUE ৳${booking.totalCost - booking.advancePaid}';

    final scoreboardText = isCancelled
        ? 'CANCELLED'
        : booking.status.toLowerCase() == 'completed'
            ? 'FULL TIME'
            : 'READY\nTO PLAY';

    // Fixed logical 780x440 canvas scaled crisply via FittedBox so proportions
    // match the retro stadium admission ticket template on every screen size.
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 780,
        height: 440,
        child: PhysicalShape(
          clipper: const _ScallopedTicketClipper(stubFraction: 0.715),
          color: theme.paperColor,
          elevation: 12,
          shadowColor: Colors.black87,
          child: ClipPath(
            clipper: const _ScallopedTicketClipper(stubFraction: 0.715),
            child: CustomPaint(
              foregroundPainter: _TicketPerforationPainter(
                stubFraction: 0.715,
                dotColor: const Color(0xFF17313E),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    // ================= LEFT MAIN TICKET BODY =================
                    Expanded(
                      flex: 715,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: theme.bodyColor,
                            border: Border.all(
                              color: const Color(0xFF0E222E),
                              width: 2.5,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Column(
                                children: [
                                  // Top Pixel-Art Stadium Illustration Area
                                  Expanded(
                                    flex: 56,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Container(color: theme.skyColor),
                                        Image.asset(
                                          theme.assetPath,
                                          fit: BoxFit.cover,
                                          alignment: Alignment.center,
                                          filterQuality: FilterQuality.none,
                                        ),
                                        // Subtle top vignette so crest pops
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              stops: const [0.0, 0.45, 0.85, 1.0],
                                              colors: [
                                                theme.skyColor.withValues(alpha: 0.72),
                                                Colors.transparent,
                                                Colors.transparent,
                                                theme.bodyColor.withValues(alpha: 0.92),
                                              ],
                                            ),
                                          ),
                                        ),
                                        // Scoreboard pill above pitch center
                                        Align(
                                          alignment: const Alignment(0.0, 0.34),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF0F2434).withValues(alpha: 0.92),
                                              border: Border.all(
                                                color: isCancelled
                                                    ? Colors.redAccent
                                                    : theme.frameBorderColor,
                                                width: 1.8,
                                              ),
                                            ),
                                            child: Text(
                                              scoreboardText,
                                              textAlign: TextAlign.center,
                                              style: _pixelStyle(
                                                size: 9.5,
                                                color: isCancelled
                                                    ? const Color(0xFFFF8A8A)
                                                    : const Color(0xFFB9F6CA),
                                                height: 1.15,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Retro Crest Banner Header with Venue Name
                                        Align(
                                          alignment: Alignment.topCenter,
                                          child: Padding(
                                            padding: const EdgeInsets.only(top: 10),
                                            child: _buildCrestBanner(theme),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Bottom Green Metadata Panel
                                  Expanded(
                                    flex: 44,
                                    child: Container(
                                      width: double.infinity,
                                      color: theme.bodyColor,
                                      padding: const EdgeInsets.fromLTRB(22, 8, 92, 12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          _buildInfoRow(
                                            'BOOKING ID:',
                                            '#${booking.bookingId.toUpperCase()}  •  CAPTAIN: ${holderName.toUpperCase()}',
                                            highlight: true,
                                            goldColor: theme.accentGold,
                                          ),
                                          _buildInfoRow('DATE:', dateStr),
                                          _buildInfoRow('TIME:', timeStr),
                                          _buildInfoRow(
                                            'PITCH:',
                                            '$zoneStr ZONE • $formatStr $surfaceStr',
                                          ),
                                          _buildInfoRow(
                                            'ACCESS:',
                                            'TEAM PASS (UP TO ${booking.playerCount} PLAYERS • ৳${booking.splitPerPlayer}/EA)',
                                          ),
                                          _buildInfoRow(
                                            'STATUS:',
                                            statusStr,
                                            valueColor: isCancelled
                                                ? const Color(0xFFFFB4B4)
                                                : const Color(0xFFD4F833),
                                          ),
                                          _buildInfoRow(
                                            'LOCATION:',
                                            booking.turfAddress.toUpperCase(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Retro Art-Deco / Pixel Corner Ornaments
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _RetroCornerFramePainter(
                                      color: theme.frameBorderColor,
                                    ),
                                  ),
                                ),
                              ),

                              // Floating Pixel Sport Emblem (Bottom Right of Main Body)
                              Positioned(
                                right: 18,
                                bottom: 26,
                                child: _PixelSportBadge(
                                  sport: theme.sport,
                                  size: 68,
                                  accentColor: theme.accentGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ================= RIGHT TICKET STUB =================
                    Expanded(
                      flex: 285,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: theme.stubColor,
                            border: Border.all(
                              color: const Color(0xFF0E222E),
                              width: 2.5,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Corner ornaments on stub
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _RetroCornerFramePainter(
                                      color: theme.frameBorderColor.withValues(alpha: 0.75),
                                      compact: true,
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  // Vertical Rotated "TICKET STUB" Strip
                                  SizedBox(
                                    width: 52,
                                    child: Center(
                                      child: RotatedBox(
                                        quarterTurns: 3,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'TICKET STUB',
                                              style: _pixelStyle(
                                                size: 16,
                                                color: theme.paperColor,
                                                letterSpacing: 2.0,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              theme.stubSubtitle,
                                              style: _pixelStyle(
                                                size: 8.5,
                                                color: theme.paperColor.withValues(alpha: 0.85),
                                                letterSpacing: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Dashed Vertical Inner Stub Line
                                  CustomPaint(
                                    size: const Size(2, double.infinity),
                                    painter: _VerticalDashedLinePainter(
                                      color: theme.paperColor.withValues(alpha: 0.65),
                                    ),
                                  ),

                                  // Right QR + Barcode + Gate Admission Column
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 14,
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Crisp White Scannable QR + 1D Barcode Card
                                          Container(
                                            padding: const EdgeInsets.fromLTRB(7, 7, 7, 5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1FBF6),
                                              border: Border.all(
                                                color: const Color(0xFF0E222E),
                                                width: 2,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                QrImageView(
                                                  data: booking.qrData,
                                                  version: QrVersions.auto,
                                                  size: 102,
                                                  padding: EdgeInsets.zero,
                                                  eyeStyle: const QrEyeStyle(
                                                    eyeShape: QrEyeShape.square,
                                                    color: Color(0xFF0F2330),
                                                  ),
                                                  dataModuleStyle: const QrDataModuleStyle(
                                                    dataModuleShape: QrDataModuleShape.square,
                                                    color: Color(0xFF0F2330),
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                // 1D Barcode Bars
                                                SizedBox(
                                                  width: 102,
                                                  height: 24,
                                                  child: CustomPaint(
                                                    painter: _BarcodePainter(
                                                      seed: booking.bookingId.hashCode,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  booking.bookingId.toUpperCase(),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: _pixelStyle(
                                                    size: 8.5,
                                                    color: const Color(0xFF0F2330),
                                                    letterSpacing: 1.0,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // ADMIT ONE TEAM
                                          Text(
                                            'ADMIT ONE\nTEAM',
                                            textAlign: TextAlign.center,
                                            style: _pixelStyle(
                                              size: 13.5,
                                              color: Colors.white,
                                              height: 1.15,
                                              letterSpacing: 1.1,
                                            ),
                                          ),

                                          // SCAN AT GATE + Mini Sport & Whistle Icons
                                          Column(
                                            children: [
                                              Text(
                                                'SCAN AT GATE',
                                                style: _pixelStyle(
                                                  size: 9.5,
                                                  color: theme.accentGold,
                                                  letterSpacing: 1.0,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  _PixelSportBadge(
                                                    sport: theme.sport,
                                                    size: 26,
                                                    accentColor: theme.accentGold,
                                                    showSparkles: false,
                                                  ),
                                                  const SizedBox(width: 10),
                                                  const Icon(
                                                    Icons.sports_rounded,
                                                    color: Color(0xFFD5E6EE),
                                                    size: 26,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),

                                          // Footwear / Sport Rules Footer
                                          Text(
                                            theme.gateRules,
                                            textAlign: TextAlign.center,
                                            style: _pixelStyle(
                                              size: 7.5,
                                              color: theme.paperColor.withValues(alpha: 0.9),
                                              height: 1.25,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrestBanner(_SportTicketTheme theme) {
    final venueTitle = booking.turfName.toUpperCase();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top Shield + Lightning Bolts + Sport Ball
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, color: theme.accentGold, size: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: theme.stubColor,
                border: Border.all(color: theme.paperColor, width: 2),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: theme.accentGold, size: 12),
                  const SizedBox(width: 4),
                  _PixelSportBadge(
                    sport: theme.sport,
                    size: 20,
                    accentColor: theme.accentGold,
                    showSparkles: false,
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star_rounded, color: theme.accentGold, size: 12),
                ],
              ),
            ),
            Icon(Icons.bolt_rounded, color: theme.accentGold, size: 20),
          ],
        ),
        // Main Stadium Name Plate
        Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF173147),
            border: Border.all(color: theme.paperColor, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                offset: Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Text(
            venueTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: _pixelStyle(
              size: venueTitle.length > 24 ? 14.5 : 17.5,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
        // Ribbon Subtitle
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(
            color: theme.paperColor,
            border: Border.all(color: const Color(0xFF0E222E), width: 1.8),
          ),
          child: Text(
            theme.ribbonSubtitle,
            style: _pixelStyle(
              size: 8.5,
              color: const Color(0xFF0E222E),
              letterSpacing: 1.1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool highlight = false,
    Color? valueColor,
    Color? goldColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: _pixelStyle(
              size: 10.2,
              color: const Color(0xFFB9E6D2),
              letterSpacing: 0.7,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _pixelStyle(
              size: 10.5,
              color: valueColor ??
                  (highlight ? (goldColor ?? Colors.white) : Colors.white),
              letterSpacing: 0.7,
            ),
          ),
        ),
      ],
    );
  }

  TextStyle _pixelStyle({
    required double size,
    required Color color,
    double letterSpacing = 0.8,
    double height = 1.1,
  }) {
    return GoogleFonts.silkscreen(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}

class _SportTicketTheme {
  final String sport;
  final String assetPath;
  final Color paperColor;
  final Color skyColor;
  final Color bodyColor;
  final Color stubColor;
  final Color frameBorderColor;
  final Color accentGold;
  final String ribbonSubtitle;
  final String stubSubtitle;
  final String gateRules;

  const _SportTicketTheme({
    required this.sport,
    required this.assetPath,
    required this.paperColor,
    required this.skyColor,
    required this.bodyColor,
    required this.stubColor,
    required this.frameBorderColor,
    required this.accentGold,
    required this.ribbonSubtitle,
    required this.stubSubtitle,
    required this.gateRules,
  });
}

/// Custom clipper creating scalloped postage-stamp outer edges and two large
/// semi-circular tear-off notches between the main body and stub.
class _ScallopedTicketClipper extends CustomClipper<Path> {
  final double stubFraction;

  const _ScallopedTicketClipper({this.stubFraction = 0.715});

  @override
  Path getClip(Size size) {
    const double scallopRadius = 5.5;
    const double scallopStep = 20.0;
    const double tearRadius = 12.0;
    final double stubX = size.width * stubFraction;

    final path = Path();
    path.moveTo(0, 0);

    // Top edge with scallops + tear notch at stubX
    double x = scallopStep;
    while (x < size.width - scallopRadius) {
      if ((x - stubX).abs() < tearRadius + scallopRadius) {
        final notchStart = stubX - tearRadius;
        if (notchStart > path.getBounds().right) {
          path.lineTo(notchStart, 0);
        }
        path.arcToPoint(
          Offset(stubX + tearRadius, 0),
          radius: const Radius.circular(tearRadius),
          clockwise: false,
        );
        x = stubX + tearRadius + scallopStep * 0.6;
        continue;
      }
      path.lineTo(x - scallopRadius, 0);
      path.arcToPoint(
        Offset(x + scallopRadius, 0),
        radius: const Radius.circular(scallopRadius),
        clockwise: false,
      );
      x += scallopStep;
    }
    path.lineTo(size.width, 0);

    // Right edge with scallops
    double y = scallopStep;
    while (y < size.height - scallopRadius) {
      path.lineTo(size.width, y - scallopRadius);
      path.arcToPoint(
        Offset(size.width, y + scallopRadius),
        radius: const Radius.circular(scallopRadius),
        clockwise: false,
      );
      y += scallopStep;
    }
    path.lineTo(size.width, size.height);

    // Bottom edge (right to left) with scallops + tear notch at stubX
    x = size.width - scallopStep;
    while (x > scallopRadius) {
      if ((x - stubX).abs() < tearRadius + scallopRadius) {
        path.lineTo(stubX + tearRadius, size.height);
        path.arcToPoint(
          Offset(stubX - tearRadius, size.height),
          radius: const Radius.circular(tearRadius),
          clockwise: false,
        );
        x = stubX - tearRadius - scallopStep * 0.6;
        continue;
      }
      path.lineTo(x + scallopRadius, size.height);
      path.arcToPoint(
        Offset(x - scallopRadius, size.height),
        radius: const Radius.circular(scallopRadius),
        clockwise: false,
      );
      x -= scallopStep;
    }
    path.lineTo(0, size.height);

    // Left edge (bottom to top) with scallops
    y = size.height - scallopStep;
    while (y > scallopRadius) {
      path.lineTo(0, y + scallopRadius);
      path.arcToPoint(
        Offset(0, y - scallopRadius),
        radius: const Radius.circular(scallopRadius),
        clockwise: false,
      );
      y -= scallopStep;
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _ScallopedTicketClipper oldClipper) =>
      oldClipper.stubFraction != stubFraction;
}

/// Paints circular perforation punch-dots along the vertical tear line.
class _TicketPerforationPainter extends CustomPainter {
  final double stubFraction;
  final Color dotColor;

  const _TicketPerforationPainter({
    required this.stubFraction,
    required this.dotColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width * stubFraction;
    final paint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    for (double y = 22; y < size.height - 20; y += 10) {
      canvas.drawCircle(Offset(x, y), 2.2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints retro pixel/Art-Deco stepped corner brackets matching the template.
class _RetroCornerFramePainter extends CustomPainter {
  final Color color;
  final bool compact;

  const _RetroCornerFramePainter({
    required this.color,
    this.compact = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final double m = compact ? 5.0 : 7.0;
    final double arm = compact ? 16.0 : 26.0;
    final double box = compact ? 6.0 : 9.0;

    void drawCorner(double cx, double cy, double dx, double dy) {
      // Outer L arm
      canvas.drawLine(Offset(cx, cy), Offset(cx + dx * arm, cy), paint);
      canvas.drawLine(Offset(cx, cy), Offset(cx, cy + dy * arm), paint);
      // Inner stepped square
      final rect = Rect.fromPoints(
        Offset(cx + dx * 3, cy + dy * 3),
        Offset(cx + dx * (3 + box), cy + dy * (3 + box)),
      );
      canvas.drawRect(rect, paint);
    }

    drawCorner(m, m, 1, 1);
    drawCorner(size.width - m, m, -1, 1);
    drawCorner(m, size.height - m, 1, -1);
    drawCorner(size.width - m, size.height - m, -1, -1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VerticalDashedLinePainter extends CustomPainter {
  final Color color;
  const _VerticalDashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8;
    for (double y = 10; y < size.height - 10; y += 9) {
      canvas.drawLine(Offset(0, y), Offset(0, y + 5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Deterministic 1D barcode painter for the ticket stub.
class _BarcodePainter extends CustomPainter {
  final int seed;
  const _BarcodePainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(seed);
    final paint = Paint()
      ..color = const Color(0xFF0F2330)
      ..style = PaintingStyle.fill;

    double x = 0;
    while (x < size.width - 2) {
      final barW = rand.nextBool() ? 1.5 : 2.8;
      final gapW = rand.nextBool() ? 1.4 : 2.2;
      if (x + barW <= size.width) {
        canvas.drawRect(Rect.fromLTWH(x, 0, barW, size.height), paint);
      }
      x += barW + gapW;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.seed != seed;
}

/// Sport-specific pixel-styled emblem badge (Football / Cricket / Badminton).
class _PixelSportBadge extends StatelessWidget {
  final String sport;
  final double size;
  final Color accentColor;
  final bool showSparkles;

  const _PixelSportBadge({
    required this.sport,
    required this.size,
    required this.accentColor,
    this.showSparkles = true,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color bg;
    Color fg;
    switch (sport) {
      case 'Cricket':
        icon = Icons.sports_cricket_rounded;
        bg = const Color(0xFFB8292F);
        fg = const Color(0xFFFFF3D1);
        break;
      case 'Badminton':
        icon = Icons.sports_tennis_rounded;
        bg = const Color(0xFF1A4B6E);
        fg = const Color(0xFFE8FFF8);
        break;
      default:
        icon = Icons.sports_soccer_rounded;
        bg = const Color(0xFFF3F8F5);
        fg = const Color(0xFF102533);
    }

    return SizedBox(
      width: showSparkles ? size + 14 : size,
      height: showSparkles ? size + 10 : size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF0F2330), width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  offset: Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Icon(icon, size: size * 0.72, color: fg),
          ),
          if (showSparkles) ...[
            Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.auto_awesome, size: 14, color: accentColor),
            ),
            Positioned(
              bottom: 2,
              left: 0,
              child: Icon(
                Icons.auto_awesome,
                size: 11,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
