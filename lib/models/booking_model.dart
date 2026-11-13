enum BookingStatus {
  confirmed,
  completed,
  cancelled,
}

class BookingModel {
  final String id;
  final String groundId;
  final String groundName;
  final String groundLocation;
  final DateTime date;
  final String timeLabel;
  final int totalPrice;
  final String playerName;
  final String playerPhone;
  final int playersCount;
  final String? note;
  final BookingStatus status;

  const BookingModel({
    required this.id,
    required this.groundId,
    required this.groundName,
    required this.groundLocation,
    required this.date,
    required this.timeLabel,
    required this.totalPrice,
    required this.playerName,
    required this.playerPhone,
    this.playersCount = 10,
    this.note,
    this.status = BookingStatus.confirmed,
  });

  bool get isUpcoming => status == BookingStatus.confirmed;
  bool get isPast => status == BookingStatus.completed || status == BookingStatus.cancelled;

  BookingModel copyWith({
    String? id,
    String? groundId,
    String? groundName,
    String? groundLocation,
    DateTime? date,
    String? timeLabel,
    int? totalPrice,
    String? playerName,
    String? playerPhone,
    int? playersCount,
    String? note,
    BookingStatus? status,
  }) {
    return BookingModel(
      id: id ?? this.id,
      groundId: groundId ?? this.groundId,
      groundName: groundName ?? this.groundName,
      groundLocation: groundLocation ?? this.groundLocation,
      date: date ?? this.date,
      timeLabel: timeLabel ?? this.timeLabel,
      totalPrice: totalPrice ?? this.totalPrice,
      playerName: playerName ?? this.playerName,
      playerPhone: playerPhone ?? this.playerPhone,
      playersCount: playersCount ?? this.playersCount,
      note: note ?? this.note,
      status: status ?? this.status,
    );
  }
}

