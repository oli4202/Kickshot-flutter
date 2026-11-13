enum SlotStatus {
  open,
  booked,
  blocked,
}

class SlotModel {
  final String id;
  final String groundId;
  final DateTime date;
  final String timeLabel; // e.g. "4 PM", "7 PM - 8 PM"
  final SlotStatus status;
  final String? bookedBy; // e.g. "Player A"
  final String? blockReason; // e.g. "Maintenance"

  const SlotModel({
    required this.id,
    required this.groundId,
    required this.date,
    required this.timeLabel,
    required this.status,
    this.bookedBy,
    this.blockReason,
  });

  bool get isOpen => status == SlotStatus.open;
  bool get isBooked => status == SlotStatus.booked;
  bool get isBlocked => status == SlotStatus.blocked;

  SlotModel copyWith({
    String? id,
    String? groundId,
    DateTime? date,
    String? timeLabel,
    SlotStatus? status,
    String? bookedBy,
    String? blockReason,
  }) {
    return SlotModel(
      id: id ?? this.id,
      groundId: groundId ?? this.groundId,
      date: date ?? this.date,
      timeLabel: timeLabel ?? this.timeLabel,
      status: status ?? this.status,
      bookedBy: bookedBy ?? this.bookedBy,
      blockReason: blockReason ?? this.blockReason,
    );
  }
}

