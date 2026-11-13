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
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String phone;
  final String? badgeTag; // e.g. "Top Rated", "Most Popular", "Best Value"
  final String turfSurface; // e.g. "FIFA Grade Artificial Grass", "Monofilament Astroturf"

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
    this.opens = '8 AM',
    this.closes = '1 AM',
    this.slotLengthMinutes = 60,
    this.photoUrl,
    this.rating = 4.7,
    this.reviewCount = 95,
    this.distanceKm = 2.4,
    this.phone = '+8801700000000',
    this.badgeTag,
    this.turfSurface = 'FIFA 2-Star Astroturf',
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
    double? rating,
    int? reviewCount,
    double? distanceKm,
    String? phone,
    String? badgeTag,
    String? turfSurface,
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
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceKm: distanceKm ?? this.distanceKm,
      phone: phone ?? this.phone,
      badgeTag: badgeTag ?? this.badgeTag,
      turfSurface: turfSurface ?? this.turfSurface,
    );
  }
}
