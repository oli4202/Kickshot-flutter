class BookingModel {
  final String bookingId;
  final String turfId;
  final String turfName;
  final String turfAddress;
  final String turfPhone;
  final double latitude;
  final double longitude;
  final DateTime date;
  final String timeSlot;
  final int totalCost;
  final int advancePaid;
  final bool isFullPaid;
  final String paymentMethod;
  final int playerCount;
  final int splitPerPlayer;
  final String qrData;
  final String playerName;
  final String status; // 'confirmed', 'completed', 'cancelled'
  final DateTime createdAt;

  const BookingModel({
    required this.bookingId,
    required this.turfId,
    required this.turfName,
    required this.turfAddress,
    required this.turfPhone,
    required this.latitude,
    required this.longitude,
    required this.date,
    required this.timeSlot,
    required this.totalCost,
    required this.advancePaid,
    required this.isFullPaid,
    required this.paymentMethod,
    required this.playerCount,
    required this.splitPerPlayer,
    required this.qrData,
    this.playerName = '',
    this.status = 'confirmed',
    required this.createdAt,
  });

  bool get isUpcoming => status == 'confirmed';
}

