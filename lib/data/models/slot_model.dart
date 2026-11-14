enum SlotState {
  available,
  booked,
  offlineBooked,
}

class SlotModel {
  final String id;
  final String turfId;
  final DateTime date;
  final int startHour; // 0 to 23
  final double durationHours;
  final int price;
  final bool isPeakNight;
  final SlotState status;
  final String? bookedBy;

  const SlotModel({
    required this.id,
    required this.turfId,
    required this.date,
    required this.startHour,
    this.durationHours = 1.0,
    required this.price,
    required this.isPeakNight,
    this.status = SlotState.available,
    this.bookedBy,
  });

  bool get isAvailable => status == SlotState.available;
  bool get isBooked => status == SlotState.booked || status == SlotState.offlineBooked;

  String get timeRangeLabel {
    final startPeriod = startHour >= 12 ? 'PM' : 'AM';
    final displayStart = startHour > 12 ? startHour - 12 : (startHour == 0 ? 12 : startHour);
    final endH = (startHour + durationHours.toInt()) % 24;
    final endPeriod = endH >= 12 ? 'PM' : 'AM';
    final displayEnd = endH > 12 ? endH - 12 : (endH == 0 ? 12 : endH);
    return '$displayStart $startPeriod - $displayEnd $endPeriod';
  }

  SlotModel copyWith({
    String? id,
    String? turfId,
    DateTime? date,
    int? startHour,
    double? durationHours,
    int? price,
    bool? isPeakNight,
    SlotState? status,
    String? bookedBy,
  }) {
    return SlotModel(
      id: id ?? this.id,
      turfId: turfId ?? this.turfId,
      date: date ?? this.date,
      startHour: startHour ?? this.startHour,
      durationHours: durationHours ?? this.durationHours,
      price: price ?? this.price,
      isPeakNight: isPeakNight ?? this.isPeakNight,
      status: status ?? this.status,
      bookedBy: bookedBy ?? this.bookedBy,
    );
  }
}

