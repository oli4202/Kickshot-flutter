import 'package:flutter/foundation.dart';
import '../models/ground_model.dart';

class GroundProvider with ChangeNotifier {
  final List<GroundModel> _grounds = [
    const GroundModel(
      id: 'ground_1',
      name: 'Goal Arena',
      location: 'Zindabazar, Sylhet',
      area: 'Zindabazar',
      city: 'Sylhet',
      pricePerHour: 1800,
      availableSlotsCount: 6,
      description:
          'Indoor turf with a fresh synthetic surface, changing rooms and floodlights. Add the real description when data is connected.',
      features: ['5-a-side', 'Floodlights', 'Parking'],
      opens: '4 PM',
      closes: '12 AM',
      slotLengthMinutes: 60,
    ),
    const GroundModel(
      id: 'ground_2',
      name: 'Kick Zone',
      location: 'Amberkhana, Sylhet',
      area: 'Amberkhana',
      city: 'Sylhet',
      pricePerHour: 2200,
      availableSlotsCount: 3,
      description:
          'Top quality astroturf suitable for 7-a-side games with high powered LED floodlights and player lounge.',
      features: ['7-a-side', 'Floodlights', 'Cafeteria'],
      opens: '4 PM',
      closes: '12 AM',
      slotLengthMinutes: 60,
    ),
  ];

  GroundModel? _selectedGround;
  String _selectedFilter = 'All';
  String _searchQuery = '';

  List<GroundModel> get grounds {
    return _grounds.where((ground) {
      final matchesSearch = ground.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ground.location.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;

      if (_selectedFilter == 'Price') {
        return ground.pricePerHour <= 2000;
      } else if (_selectedFilter == 'Available now') {
        return ground.availableSlotsCount > 0;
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
