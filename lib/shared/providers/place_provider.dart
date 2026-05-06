import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/models/place_model.dart';

// Connectivity checker provider
final connectivityCheckerProvider = Provider((ref) => ConnectivityChecker());

class ConnectivityChecker {
  Future<bool> isConnected() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }
}

typedef NearbyPlacesParams = Map<String, Object?>;

final popularPlacesProvider = FutureProvider<List<Place>>((ref) async {
  try {
    final connectivityChecker = ref.read(connectivityCheckerProvider);
    final isConnected = await connectivityChecker.isConnected();
    
    if (!isConnected) {
      // Return cached data or empty list when offline
      return _getPopularPlacesFallback();
    }

    final firestore = FirebaseFirestore.instance;
    final snapshot = await firestore
        .collection('places')
        .where('isActive', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(10)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Place(
        id: doc.id,
        name: data['name'] ?? '',
        icon: data['icon'] ?? 'store',
        color: data['color'] ?? '#D4500A',
        rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
        latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
        category: data['category'] ?? 'عام',
        deliveryTime: data['deliveryTime'] ?? '~25 دقيقة',
      );
    }).toList();
  } catch (e) {
    // Fallback to mock data if Firestore fails
    return _getPopularPlacesFallback();
  }
});

final nearbyPlacesProvider = FutureProvider.family<List<Place>, NearbyPlacesParams>((ref, params) async {
  try {
    final connectivityChecker = ref.read(connectivityCheckerProvider);
    final isConnected = await connectivityChecker.isConnected();
    
    if (!isConnected) {
      return _getNearbyPlacesFallback(params);
    }

    final latitude = (params['latitude'] as num?)?.toDouble() ?? 24.5247;
    final longitude = (params['longitude'] as num?)?.toDouble() ?? 39.5692;
    final radius = (params['radius'] as num?)?.toDouble() ?? 5.0;
    final category = params['category'] as String?;

    final firestore = FirebaseFirestore.instance;
    Query query = firestore
        .collection('places')
        .where('isActive', isEqualTo: true);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    final snapshot = await query.get();

    // Filter by distance (simple calculation for demo)
    final places = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Place(
        id: doc.id,
        name: data['name'] ?? '',
        icon: data['icon'] ?? 'store',
        color: data['color'] ?? '#D4500A',
        rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
        latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
        category: data['category'] ?? 'عام',
        deliveryTime: data['deliveryTime'] ?? '~25 دقيقة',
      );
    }).toList();

    // Filter by distance (simplified - in production use proper geohashing)
    return places.where((place) {
      final distance = _calculateDistance(
        latitude, longitude,
        place.latitude, place.longitude,
      );
      return distance <= radius;
    }).toList();
  } catch (e) {
    return _getNearbyPlacesFallback(params);
  }
});

// Fallback functions for offline/error scenarios
List<Place> _getPopularPlacesFallback() {
  return [
    const Place(
      id: '101',
      name: 'مطعم المدينة',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.7,
      latitude: 24.5247,
      longitude: 39.5692,
      category: 'مطاعم',
      deliveryTime: '~30 دقيقة',
    ),
    const Place(
      id: '102',
      name: 'صيدلية النور',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.5,
      latitude: 24.5237,
      longitude: 39.5682,
      category: 'صيدليات',
      deliveryTime: '~15 دقيقة',
    ),
    const Place(
      id: '103',
      name: 'سوق الخير',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: 24.5257,
      longitude: 39.5672,
      category: 'سوبرماركت',
      deliveryTime: '~25 دقيقة',
    ),
    const Place(
      id: '104',
      name: 'كافيه لافا',
      icon: 'cafe',
      color: '#F59E0B',
      rating: 4.2,
      latitude: 24.5262,
      longitude: 39.5710,
      category: 'كافيهات',
      deliveryTime: '~20 دقيقة',
    ),
  ];
}

List<Place> _getNearbyPlacesFallback(NearbyPlacesParams params) {
  final latitude = (params['latitude'] as num?)?.toDouble() ?? 24.5247;
  final longitude = (params['longitude'] as num?)?.toDouble() ?? 39.5692;
  
  return [
    Place(
      id: '1',
      name: 'مطعم قريب',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.6,
      latitude: latitude + 0.002,
      longitude: longitude + 0.002,
      category: 'مطاعم',
      deliveryTime: '~30 دقيقة',
    ),
    Place(
      id: '2',
      name: 'صيدلية قريبة',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.3,
      latitude: latitude - 0.002,
      longitude: longitude + 0.001,
      category: 'صيدليات',
      deliveryTime: '~15 دقيقة',
    ),
    Place(
      id: '3',
      name: 'سوبرماركت',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: latitude + 0.001,
      longitude: longitude - 0.002,
      category: 'سوبرماركت',
      deliveryTime: '~25 دقيقة',
    ),
  ];
}

// Calculate distance between two points (simplified)
double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double earthRadius = 6371; // km
  final double dLat = (lat2 - lat1).toRadians();
  final double dLon = (lon2 - lon1).toRadians();
  
  final double a = 
      (dLat / 2).sin() * (dLat / 2).sin() +
      lat1.toRadians().cos() * lat2.toRadians().cos() *
      (dLon / 2).sin() * (dLon / 2).sin();
  final double c = 2 * a.sqrt().asin();
  
  return earthRadius * c;
}

extension _DoubleExtension on double {
  double toRadians() => this * (3.14159265359 / 180);
  double sin() => math.sin(this);
  double cos() => math.cos(this);
  double asin() => math.asin(this);
  double sqrt() => math.sqrt(this);
}

