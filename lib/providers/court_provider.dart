import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/court.dart';
import '../models/review.dart';
import '../services/court_service.dart';

class CourtProvider with ChangeNotifier {
  final CourtService _courtService = CourtService();

  List<Court> _courts = [];
  List<Court> _filteredCourts = [];
  Court? _selectedCourt;
  List<Review> _courtReviews = [];
  bool _isLoading = false;
  Position? _currentPosition;
  String _searchQuery = '';
  CourtType? _filterType;

  List<Court> get courts => _filteredCourts;
  Court? get selectedCourt => _selectedCourt;
  List<Review> get courtReviews => _courtReviews;
  bool get isLoading => _isLoading;
  Position? get currentPosition => _currentPosition;
  String get searchQuery => _searchQuery;
  CourtType? get filterType => _filterType;

  CourtProvider() {
    _loadCourts();
  }

  void _loadCourts() {
    try {
      _courtService.getCourts().listen((courts) {
        _courts = courts;
        _applyFilters();
      }, onError: (error) {
        // If Firestore is not available, load mock data for testing
        _loadMockCourts();
      });
    } catch (e) {
      // If there's an error initializing Firestore, load mock data
      _loadMockCourts();
    }
  }

  void _loadMockCourts() {
    // Mock courts data for testing when Firestore is not available
    _courts = [
      Court(
        id: 'mock-court-1',
        name: 'Rizal Memorial Basketball Court',
        address: 'Rizal Park, Manila',
        latitude: 14.5831,
        longitude: 120.9800,
        description: 'A popular outdoor basketball court in the heart of Manila.',
        type: CourtType.outdoor,
        rating: 4.2,
        reviewCount: 15,
        fee: 'Free',
        imagePaths: [],
        addedBy: 'demo-user-123',
        addedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Court(
        id: 'mock-court-2',
        name: 'Intramuros Sports Center',
        address: 'Intramuros, Manila',
        latitude: 14.5900,
        longitude: 120.9750,
        description: 'Indoor basketball facility with multiple courts.',
        type: CourtType.indoor,
        rating: 4.5,
        reviewCount: 23,
        fee: '₱50/hour',
        imagePaths: [],
        addedBy: 'demo-user-123',
        addedAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
      Court(
        id: 'mock-court-3',
        name: 'Barangay Basketball Court',
        address: 'Tondo, Manila',
        latitude: 14.6200,
        longitude: 120.9700,
        description: 'Community basketball court available for public use.',
        type: CourtType.barangay,
        rating: 3.8,
        reviewCount: 8,
        fee: 'Free',
        imagePaths: [],
        addedBy: 'demo-user-123',
        addedAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];
    _applyFilters();
  }

  void _applyFilters() {
    List<Court> filtered = _courts;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((court) {
        return court.name.toLowerCase().contains(query) ||
               court.address.toLowerCase().contains(query);
      }).toList();
    }

    // Apply type filter
    if (_filterType != null) {
      filtered = filtered.where((court) => court.type == _filterType).toList();
    }

    _filteredCourts = filtered;
    notifyListeners();
  }

  Future<void> searchCourts(String query) async {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByType(CourtType? type) {
    _filterType = type;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterType = null;
    _applyFilters();
  }

  Future<void> getCourtsNearLocation(double radiusKm) async {
    if (_currentPosition == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final courts = await _courtService.getCourtsNearLocation(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        radiusKm,
      );
      _filteredCourts = courts;
    } catch (e) {
      // Error getting courts near location: $e
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectCourt(String courtId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedCourt = await _courtService.getCourtById(courtId);
      if (_selectedCourt != null) {
        _loadCourtReviews(courtId);
      }
    } catch (e) {
      // Error selecting court: $e
    }

    _isLoading = false;
    notifyListeners();
  }

  void _loadCourtReviews(String courtId) {
    try {
      _courtService.getCourtReviews(courtId).listen((reviews) {
        _courtReviews = reviews;
        notifyListeners();
      }, onError: (error) {
        // Load mock reviews if Firestore is not available
        _loadMockReviews(courtId);
      });
    } catch (e) {
      // Load mock reviews if there's an error
      _loadMockReviews(courtId);
    }
  }

  void _loadMockReviews(String courtId) {
    // Mock reviews data for testing
    final mockReviews = [
      Review(
        id: 'mock-review-1',
        courtId: courtId,
        userId: 'demo-user-123',
        userName: 'Demo User',
        rating: 4.5,
        comment: 'Great court! Well maintained and clean. Perfect for weekend games.',
        imagePaths: [],
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      Review(
        id: 'mock-review-2',
        courtId: courtId,
        userId: 'mock-user-1',
        userName: 'Basketball Fan',
        rating: 4.0,
        comment: 'Good facilities but can get crowded during peak hours.',
        imagePaths: [],
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
      Review(
        id: 'mock-review-3',
        courtId: courtId,
        userId: 'mock-user-2',
        userName: 'Court Regular',
        rating: 5.0,
        comment: 'Amazing experience! The lighting is perfect for evening games.',
        imagePaths: [],
        createdAt: DateTime.now().subtract(const Duration(days: 21)),
      ),
    ];

    _courtReviews = mockReviews.where((review) => review.courtId == courtId).toList();
    notifyListeners();
  }

  Future<void> addCourt(Court court) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _courtService.addCourt(court);
      // Court will be added to the list via the stream listener
    } catch (e) {
      // Error adding court: $e
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateCourt(Court court) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _courtService.updateCourt(court);
      // Court will be updated in the list via the stream listener
    } catch (e) {
      // Error updating court: $e
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteCourt(String courtId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _courtService.deleteCourt(courtId);
      // Court will be removed from the list via the stream listener
    } catch (e) {
      // Error deleting court: $e
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addReview(String courtId, Review review) async {
    try {
      await _courtService.addReview(courtId, review);
      // Reviews will be updated via the stream listener
    } catch (e) {
      // Error adding review: $e
      rethrow;
    }
  }

  Future<void> updateReview(String courtId, Review review) async {
    try {
      await _courtService.updateReview(courtId, review);
      // Reviews will be updated via the stream listener
    } catch (e) {
      // Error updating review: $e
      rethrow;
    }
  }

  Future<void> deleteReview(String courtId, String reviewId) async {
    try {
      await _courtService.deleteReview(courtId, reviewId);
      // Reviews will be updated via the stream listener
    } catch (e) {
      // Error deleting review: $e
      rethrow;
    }
  }

  Future<Position> getCurrentLocation() async {
    try {
      _currentPosition = await _courtService.getCurrentLocation();
      notifyListeners();
      return _currentPosition!;
    } catch (e) {
      // Error getting current location: $e
      rethrow;
    }
  }

  // Get courts sorted by distance from current location
  List<Court> getCourtsSortedByDistance() {
    if (_currentPosition == null) return _filteredCourts;

    final courtsWithDistance = _filteredCourts.map((court) {
      final distance = _calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        court.latitude,
        court.longitude,
      );
      return {'court': court, 'distance': distance};
    }).toList();

    courtsWithDistance.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

    return courtsWithDistance.map((item) => item['court'] as Court).toList();
  }

  // Get courts sorted by rating
  List<Court> getCourtsSortedByRating() {
    final sortedCourts = List<Court>.from(_filteredCourts);
    sortedCourts.sort((a, b) => b.rating.compareTo(a.rating));
    return sortedCourts;
  }

  // Get courts sorted by review count
  List<Court> getCourtsSortedByReviewCount() {
    final sortedCourts = List<Court>.from(_filteredCourts);
    sortedCourts.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    return sortedCourts;
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);

    final double c = 2 * math.asin(math.sqrt(a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.141592653589793 / 180);
  }
}
