import 'package:flutter/foundation.dart';
import '../models/ground_model.dart';

class GroundProvider with ChangeNotifier {
  final List<GroundModel> _grounds = [
    // 1. Futsal Arena Sports Center
    const GroundModel(
      id: 'futsal_arena',
      name: 'Futsal Arena Sports Center',
      location: 'Road No. 4, Boroikandi, Dakshin Surma',
      area: 'Dakshin Surma',
      city: 'Sylhet',
      pricePerHour: 1400,
      availableSlotsCount: 6,
      description:
          'One of Sylhet\'s premier indoor sports complexes featuring FIFA-grade artificial turf, high-mast LED floodlighting, gallery seating for spectators, spacious changing rooms, and an attached cafe.',
      features: ['6-a-side', 'Floodlights', 'Cafe & Lounge', 'Gallery', 'Parking'],
      opens: '8 AM',
      closes: '11 PM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1529900748604-07564a03e7a6?w=800&q=80',
      rating: 4.8,
      reviewCount: 168,
      distanceKm: 3.2,
      phone: '+880 1711-234567',
      badgeTag: 'Most Popular',
      turfSurface: 'FIFA Grade 50mm Astroturf',
    ),

    // 2. The Goal Station
    const GroundModel(
      id: 'the_goal_station',
      name: 'The Goal Station',
      location: 'Mirapara, Tilagor, Sylhet',
      area: 'Tilagor',
      city: 'Sylhet',
      pricePerHour: 850,
      availableSlotsCount: 5,
      description:
          'High-energy 5-a-side football turf in Tilagor. Surrounded by heavy-duty safety netting and glare-free floodlights. Bibs and high-quality size 4 and 5 match balls are provided with every booking.',
      features: ['5-a-side', 'Floodlights', 'Bibs & Balls', 'Seating', 'Washrooms'],
      opens: '9 AM',
      closes: '1 AM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800&q=80',
      rating: 4.7,
      reviewCount: 114,
      distanceKm: 2.1,
      phone: '+880 1722-345678',
      badgeTag: 'Best Value',
      turfSurface: 'Monofilament Synthetic Grass',
    ),

    // 3. Ball Park
    const GroundModel(
      id: 'ball_park_sylhet',
      name: 'Ball Park Turf',
      location: 'Block A, Road No. 1, Shahjalal Uposhahar',
      area: 'Uposhahar',
      city: 'Sylhet',
      pricePerHour: 800,
      availableSlotsCount: 6,
      description:
          'Centrally located in Shahjalal Uposhahar, Ball Park delivers a professional futsal environment with cushioned shock-pad underlay, bright floodlights for night matches, and shower facilities.',
      features: ['5-a-side', 'Shock-pad Turf', 'Floodlights', 'Showers', 'Parking'],
      opens: '7 AM',
      closes: '1 AM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1556056504-5c7696c4c28d?w=800&q=80',
      rating: 4.9,
      reviewCount: 220,
      distanceKm: 1.5,
      phone: '+880 1733-456789',
      badgeTag: 'Top Rated',
      turfSurface: 'Pro Futsal Rubber Infill',
    ),

    // 4. IS Sports Indoor Football Turf
    const GroundModel(
      id: 'is_sports_sylhet',
      name: 'IS Sports Indoor Turf',
      location: 'Prantik-22, East Subidbazar, Sylhet',
      area: 'Subidbazar',
      city: 'Sylhet',
      pricePerHour: 800,
      availableSlotsCount: 4,
      description:
          'A neighborhood favorite in East Subidbazar. Fast-paced 5-a-side enclosed turf with reliable lighting for late evening showdowns, player lockers, and chilled drinks counter.',
      features: ['5-a-side', 'Enclosed Netting', 'Floodlights', 'Lockers', 'Water'],
      opens: '8 AM',
      closes: '12 AM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1518091043644-c1d4457512c6?w=800&q=80',
      rating: 4.6,
      reviewCount: 92,
      distanceKm: 1.8,
      phone: '+880 1744-567890',
      badgeTag: 'Community Choice',
      turfSurface: 'High Density 40mm Astroturf',
    ),

    // 5. Soccer Zone Sylhet
    const GroundModel(
      id: 'soccer_zone_sylhet',
      name: 'Soccer Zone Sylhet',
      location: '31/E, Kazitula (Beside Shahjalal Servicing Center)',
      area: 'Kazitula',
      city: 'Sylhet',
      pricePerHour: 850,
      availableSlotsCount: 5,
      description:
          'Located in the heart of Kazitula, Soccer Zone offers a pristine artificial pitch with electronic scoreboard, referee assistance upon request, and dedicated vehicle parking.',
      features: ['5-a-side', 'Scoreboard', 'Floodlights', 'Parking', 'Washroom'],
      opens: '8 AM',
      closes: '12 AM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80',
      rating: 4.7,
      reviewCount: 125,
      distanceKm: 1.2,
      phone: '+880 1755-678901',
      badgeTag: 'Popular',
      turfSurface: 'All-Weather Synthetic Turf',
    ),

    // 6. Indoor Park Mejortila
    const GroundModel(
      id: 'indoor_park_mejortila',
      name: 'Indoor Park Mejortila',
      location: 'Sayedpur, Mejortila, Sylhet',
      area: 'Mejortila',
      city: 'Sylhet',
      pricePerHour: 850,
      availableSlotsCount: 3,
      description:
          'Spacious covered turf facility serving Mejortila and Tilagor. Accommodates up to 12 players comfortably with good height clearance, quality turf, and clean dressing rooms.',
      features: ['6-a-side', 'High Ceiling', 'Floodlights', 'Dressing Room', 'Parking'],
      opens: '8 AM',
      closes: '11 PM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=80',
      rating: 4.5,
      reviewCount: 88,
      distanceKm: 4.1,
      phone: '+880 1766-789012',
      badgeTag: 'Spacious',
      turfSurface: 'Multi-Sport Synthetic Turf',
    ),

    // 7. Goal Arena (Zindabazar)
    const GroundModel(
      id: 'goal_arena_zindabazar',
      name: 'Goal Arena Zindabazar',
      location: 'Zindabazar Central, Sylhet',
      area: 'Zindabazar',
      city: 'Sylhet',
      pricePerHour: 1200,
      availableSlotsCount: 6,
      description:
          'Indoor turf with a fresh synthetic surface, changing rooms and floodlights. Prime city-center location ideal for student groups and corporate evening matches.',
      features: ['5-a-side', 'Floodlights', 'Parking', 'Changing Room'],
      opens: '8 AM',
      closes: '12 AM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80',
      rating: 4.8,
      reviewCount: 142,
      distanceKm: 0.8,
      phone: '+880 1777-890123',
      badgeTag: 'City Center',
      turfSurface: 'Premium Synthetic Grass',
    ),

    // 8. Green Valley Indoor Sports
    const GroundModel(
      id: 'green_valley_kumargaon',
      name: 'Green Valley Indoor Sports',
      location: 'Near Kumargaon Bus Stand, Kumargaon',
      area: 'Kumargaon',
      city: 'Sylhet',
      pricePerHour: 750,
      availableSlotsCount: 4,
      description:
          'Accessible sports arena on the western side of Sylhet with well-maintained astroturf, LED floodlights, sound system, and viewing gallery for friendly tournaments.',
      features: ['5-a-side', 'Viewing Gallery', 'Floodlights', 'Sound System', 'Parking'],
      opens: '8 AM',
      closes: '11 PM',
      slotLengthMinutes: 60,
      photoUrl: 'https://images.unsplash.com/photo-1577223625816-7546f13df25d?w=800&q=80',
      rating: 4.5,
      reviewCount: 71,
      distanceKm: 5.0,
      phone: '+880 1788-901234',
      badgeTag: 'Budget Friendly',
      turfSurface: 'High Durability Astroturf',
    ),
  ];

  GroundModel? _selectedGround;
  String _selectedFilter = 'All';
  String _searchQuery = '';

  List<GroundModel> get grounds {
    return _grounds.where((ground) {
      final matchesSearch = ground.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ground.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ground.area.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;

      if (_selectedFilter == 'Under ৳800') {
        return ground.pricePerHour <= 800;
      } else if (_selectedFilter == 'Top Rated') {
        return ground.rating >= 4.7;
      } else if (_selectedFilter == 'Uposhahar') {
        return ground.area.toLowerCase().contains('uposhahar');
      } else if (_selectedFilter == 'Subidbazar') {
        return ground.area.toLowerCase().contains('subidbazar');
      } else if (_selectedFilter == 'Tilagor') {
        return ground.area.toLowerCase().contains('tilagor');
      } else if (_selectedFilter == 'Dakshin Surma') {
        return ground.area.toLowerCase().contains('surma');
      }
      return true;
    }).toList();
  }

  GroundModel get selectedGround => _selectedGround ?? _grounds.first;
  String get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;

  void setSelectedGround(GroundModel ground) {
    _selectedGround = ground;
    notifyListeners();
  }

  void setSelectedGroundById(String id) {
    _selectedGround = _grounds.firstWhere((g) => g.id == id, orElse: () => _grounds.first);
    notifyListeners();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addGround(GroundModel ground) {
    _grounds.insert(0, ground);
    notifyListeners();
  }
}
