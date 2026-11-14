class TurfModel {
  final String id;
  final String name;
  final String zone; // Central, East, North, West, South Surma, Outer Sylhet
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final String hours;
  final List<String> formats; // '5v5', '6v6', '7v7'
  final List<String> sports; // 'Football', 'Cricket', 'Badminton'
  final List<String> features;
  final int dayPrice;
  final int nightPrice;
  final double rating;
  final int reviewCount;
  final String dimensions;
  final String turfSurface;
  final bool isOpen247;
  final bool hasFemaleHours;
  final String? femaleHoursDetails;
  final List<String> photoUrls;

  const TurfModel({
    required this.id,
    required this.name,
    required this.zone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.hours,
    required this.formats,
    required this.sports,
    required this.features,
    required this.dayPrice,
    required this.nightPrice,
    this.rating = 4.6,
    this.reviewCount = 100,
    this.dimensions = '100 x 64 ft',
    this.turfSurface = 'FIFA 2-Star Astroturf',
    this.isOpen247 = false,
    this.hasFemaleHours = false,
    this.femaleHoursDetails,
    required this.photoUrls,
  });

  String get startingPriceText => 'From ৳$dayPrice/hr';
}

