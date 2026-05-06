import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/place_model.dart';

typedef NearbyPlacesParams = Map<String, Object?>;

final popularPlacesProvider = FutureProvider<List<Place>>((ref) async {
  return const [
    Place(
      id: '101',
      name: 'مطعم المدينة',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.7,
      latitude: 24.5247,
      longitude: 39.5692,
    ),
    Place(
      id: '102',
      name: 'صيدلية النور',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.5,
      latitude: 24.5237,
      longitude: 39.5682,
    ),
    Place(
      id: '103',
      name: 'سوق الخير',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: 24.5257,
      longitude: 39.5672,
    ),
    Place(
      id: '104',
      name: 'كافيه لافا',
      icon: 'cafe',
      color: '#F59E0B',
      rating: 4.2,
      latitude: 24.5262,
      longitude: 39.5710,
    ),
  ];
});

final nearbyPlacesProvider = FutureProvider.family<List<Place>, NearbyPlacesParams>((ref, params) async {
  // This is a lightweight stub to unblock the UI/analyzer.
  // Replace with Firestore / backend query later.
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
    ),
    Place(
      id: '2',
      name: 'صيدلية قريبة',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.3,
      latitude: latitude - 0.002,
      longitude: longitude + 0.001,
    ),
    Place(
      id: '3',
      name: 'سوبرماركت',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: latitude + 0.001,
      longitude: longitude - 0.002,
    ),
  ];
});

