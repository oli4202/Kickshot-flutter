class GroundModel {
  final String id;
  final String name;
  final String location;
  final String area;
  final String city;
  final int pricePerHour;
  final int availableSlotsCount;
  final String description;
  final List<String> features;
  final String opens;
  final String closes;
  final int slotLengthMinutes;
  final String? photoUrl;

  const GroundModel({
    required this.id,
    required this.name,
    required this.location,
    required this.area,
    required this.city,
    required this.pricePerHour,
    required this.availableSlotsCount,
    required this.description,
    required this.features,
    this.opens = '4 PM',
    this.closes = '12 AM',
    this.slotLengthMinutes = 60,
    this.photoUrl,
  });

  GroundModel copyWith({
    String? id,
    String? name,
    String? location,
    String? area,
    String? city,
    int? pricePerHour,
    int? availableSlotsCount,
    String? description,
    List<String>? features,
    String? opens,
    String? closes,
    int? slotLengthMinutes,
    String? photoUrl,
  }) {
    return GroundModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      area: area ?? this.area,
      city: city ?? this.city,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      availableSlotsCount: availableSlotsCount ?? this.availableSlotsCount,
      description: description ?? this.description,
      features: features ?? this.features,
      opens: opens ?? this.opens,
      closes: closes ?? this.closes,
      slotLengthMinutes: slotLengthMinutes ?? this.slotLengthMinutes,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
