import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/court.dart';
import '../models/review.dart';

class CourtService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all courts
  Stream<List<Court>> getCourts() {
    return _firestore.collection('courts').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Court.fromMap(doc.data())).toList();
    });
  }

  // Get courts near a location
  Future<List<Court>> getCourtsNearLocation(
    double latitude,
    double longitude,
    double radiusKm,
  ) async {
    // Note: This is a simplified implementation
    // In a real app, you might want to use GeoFirestore or similar
    final courts = await _firestore.collection('courts').get();
    final courtsList = courts.docs.map((doc) => Court.fromMap(doc.data())).toList();

    return courtsList.where((court) {
      final distance = _calculateDistance(
        latitude,
        longitude,
        court.latitude,
        court.longitude,
      );
      return distance <= radiusKm;
    }).toList();
  }

  // Get court by ID
  Future<Court?> getCourtById(String courtId) async {
    try {
      final doc = await _firestore.collection('courts').doc(courtId).get();
      if (doc.exists) {
        return Court.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      // Error getting court: $e
      return null;
    }
  }

  // Add new court
  Future<String> addCourt(Court court) async {
    final docRef = _firestore.collection('courts').doc();
    final courtWithId = court.copyWith(id: docRef.id);
    await docRef.set(courtWithId.toMap());
    return docRef.id;
  }

  // Update court
  Future<void> updateCourt(Court court) async {
    await _firestore.collection('courts').doc(court.id).update(court.toMap());
  }

  // Delete court
  Future<void> deleteCourt(String courtId) async {
    await _firestore.collection('courts').doc(courtId).delete();
  }

  // Search courts by name or address
  Future<List<Court>> searchCourts(String query) async {
    final courts = await _firestore.collection('courts').get();
    final courtsList = courts.docs.map((doc) => Court.fromMap(doc.data())).toList();

    final lowercaseQuery = query.toLowerCase();
    return courtsList.where((court) {
      return court.name.toLowerCase().contains(lowercaseQuery) ||
             court.address.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Filter courts by type
  Future<List<Court>> filterCourtsByType(CourtType type) async {
    final courts = await _firestore.collection('courts').get();
    final courtsList = courts.docs.map((doc) => Court.fromMap(doc.data())).toList();

    return courtsList.where((court) => court.type == type).toList();
  }

  // Get reviews for a court
  Stream<List<Review>> getCourtReviews(String courtId) {
    return _firestore
        .collection('courts')
        .doc(courtId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => Review.fromMap(doc.data())).toList();
        });
  }

  // Add review to court
  Future<void> addReview(String courtId, Review review) async {
    await _firestore
        .collection('courts')
        .doc(courtId)
        .collection('reviews')
        .doc(review.id)
        .set(review.toMap());

    // Update court's rating and review count
    await _updateCourtRating(courtId);
  }

  // Update review
  Future<void> updateReview(String courtId, Review review) async {
    await _firestore
        .collection('courts')
        .doc(courtId)
        .collection('reviews')
        .doc(review.id)
        .update(review.toMap());

    // Update court's rating
    await _updateCourtRating(courtId);
  }

  // Delete review
  Future<void> deleteReview(String courtId, String reviewId) async {
    await _firestore
        .collection('courts')
        .doc(courtId)
        .collection('reviews')
        .doc(reviewId)
        .delete();

    // Update court's rating and review count
    await _updateCourtRating(courtId);
  }

  // Update court rating based on reviews
  Future<void> _updateCourtRating(String courtId) async {
    final reviews = await _firestore
        .collection('courts')
        .doc(courtId)
        .collection('reviews')
        .get();

    if (reviews.docs.isEmpty) {
      await _firestore.collection('courts').doc(courtId).update({
        'rating': 0.0,
        'reviewCount': 0,
      });
      return;
    }

    double totalRating = 0;
    for (final review in reviews.docs) {
      totalRating += (review.data()['rating'] ?? 0.0).toDouble();
    }

    final averageRating = totalRating / reviews.docs.length;

    await _firestore.collection('courts').doc(courtId).update({
      'rating': averageRating,
      'reviewCount': reviews.docs.length,
    });
  }

  // Calculate distance between two points using Haversine formula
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

  // Get user's current location
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }
}
