import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/models/place_model.dart';

typedef PlaceDetailsParams = String; // placeId

final placeDetailsProvider = FutureProvider.family<Place?, PlaceDetailsParams>((ref, placeId) async {
  try {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return _getPlaceDetailsFallback(placeId);
    }

    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('places').doc(placeId).get();

    if (!doc.exists) {
      return null;
    }

    final data = doc.data()!;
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
  } catch (e) {
    return _getPlaceDetailsFallback(placeId);
  }
});

// Fallback function for offline/error scenarios
Place? _getPlaceDetailsFallback(String placeId) {
  if (placeId == 'demo' || placeId == '101') {
    return const Place(
      id: '101',
      name: 'مطعم المدينة',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.7,
      latitude: 24.5247,
      longitude: 39.5692,
      category: 'مطاعم',
      deliveryTime: '~30 دقيقة',
    );
  }
  return null;
}
