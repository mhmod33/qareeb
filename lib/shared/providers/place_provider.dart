import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

// Use a record type for value equality (Maps don't have value equality in Dart)
typedef NearbyPlacesParams = ({double latitude, double longitude, double radius, String? category});

final popularPlacesProvider = FutureProvider<List<Place>>((ref) async {
  return _getPopularPlacesFallback();
});

final nearbyPlacesProvider = FutureProvider.family<List<Place>, NearbyPlacesParams>((ref, params) async {
  return _getNearbyPlacesFallback(params);
});

/// All registered places (ابحث عن أماكن)
final allRegisteredPlacesProvider = FutureProvider<List<Place>>((ref) async {
  return _getAllRegisteredPlaces();
});

// -----------------------------------------------------------------------
// Egypt-based fallback data (Cairo area: ~30.06 N, 31.23 E)
// -----------------------------------------------------------------------

List<Place> _getPopularPlacesFallback() {
  return [
    const Place(
      id: '101',
      name: 'مطعم كايرو تاون',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.8,
      latitude: 30.0626,
      longitude: 31.2497,
      category: 'مطاعم',
      deliveryTime: '~30 دقيقة',
      address: 'ميدان التحرير، القاهرة',
      isOpen: true,
      description: 'أفضل المأكولات المصرية الأصيلة في قلب القاهرة',
    ),
    const Place(
      id: '102',
      name: 'صيدلية النيل',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.5,
      latitude: 30.0580,
      longitude: 31.2300,
      category: 'صيدليات',
      deliveryTime: '~15 دقيقة',
      address: 'شارع القصر العيني، القاهرة',
      isOpen: true,
      description: 'صيدلية متكاملة مفتوحة 24 ساعة',
    ),
    const Place(
      id: '103',
      name: 'سوبرماركت كارفور',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: 30.0700,
      longitude: 31.2600,
      category: 'سوبرماركت',
      deliveryTime: '~25 دقيقة',
      address: 'مول مصر، الشيخ زايد',
      isOpen: true,
      description: 'تسوق متنوع بأفضل الأسعار',
    ),
    const Place(
      id: '104',
      name: 'كافيه ريتاج',
      icon: 'cafe',
      color: '#F59E0B',
      rating: 4.3,
      latitude: 30.0550,
      longitude: 31.2200,
      category: 'كافيهات',
      deliveryTime: '~20 دقيقة',
      address: 'المعادي، القاهرة',
      isOpen: true,
      description: 'قهوة مختصة وحلويات فرنسية',
    ),
    const Place(
      id: '105',
      name: 'حلويات عم حسن',
      icon: 'dessert',
      color: '#EC4899',
      rating: 4.7,
      latitude: 30.0640,
      longitude: 31.2350,
      category: 'حلويات',
      deliveryTime: '~20 دقيقة',
      address: 'شارع الهرم، الجيزة',
      isOpen: true,
      description: 'أشهر حلويات شرقية في مصر',
    ),
    const Place(
      id: '106',
      name: 'مطعم الأمير',
      icon: 'restaurant',
      color: '#8B5CF6',
      rating: 4.6,
      latitude: 30.0450,
      longitude: 31.2450,
      category: 'مطاعم',
      deliveryTime: '~35 دقيقة',
      address: 'مدينة نصر، القاهرة',
      isOpen: true,
      description: 'مطبخ مصري وشرقي متنوع',
    ),
  ];
}

List<Place> _getNearbyPlacesFallback(NearbyPlacesParams params) {
  final latitude = params.latitude;
  final longitude = params.longitude;

  final places = [
    Place(
      id: '1',
      name: 'مطعم الشاطئ',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.6,
      latitude: latitude + 0.003,
      longitude: longitude + 0.003,
      category: 'مطاعم',
      deliveryTime: '~30 دقيقة',
      address: 'على بُعد خطوات منك',
      isOpen: true,
      description: 'مأكولات بحرية وشعبية',
    ),
    Place(
      id: '2',
      name: 'صيدلية الشفاء',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.3,
      latitude: latitude - 0.002,
      longitude: longitude + 0.002,
      category: 'صيدليات',
      deliveryTime: '~15 دقيقة',
      address: 'قريب منك',
      isOpen: true,
      description: 'جميع الأدوية والمستلزمات الطبية',
    ),
    Place(
      id: '3',
      name: 'سوبرماركت الأهلي',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: latitude + 0.001,
      longitude: longitude - 0.003,
      category: 'سوبرماركت',
      deliveryTime: '~25 دقيقة',
      address: 'قريب منك',
      isOpen: true,
      description: 'بقالة متكاملة بأسعار مناسبة',
    ),
    Place(
      id: '4',
      name: 'كافيه سكر',
      icon: 'cafe',
      color: '#F59E0B',
      rating: 4.2,
      latitude: latitude - 0.001,
      longitude: longitude - 0.001,
      category: 'كافيهات',
      deliveryTime: '~20 دقيقة',
      address: 'قريب منك',
      isOpen: true,
      description: 'مشروبات ساخنة وباردة',
    ),
    Place(
      id: '5',
      name: 'حلواني الفرح',
      icon: 'dessert',
      color: '#EC4899',
      rating: 4.5,
      latitude: latitude + 0.004,
      longitude: longitude - 0.001,
      category: 'حلويات',
      deliveryTime: '~20 دقيقة',
      address: 'قريب منك',
      isOpen: true,
      description: 'حلويات شرقية وغربية',
    ),
  ]
      .map((p) => p.copyWith(
            distance: calculateDistanceKm(
              latitude,
              longitude,
              p.latitude,
              p.longitude,
            ),
          ))
      .toList()
    ..sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));

  return places;
}

List<Place> _getAllRegisteredPlaces() {
  // Cairo-area places registered with Qareeb
  return [
    const Place(
      id: '201',
      name: 'مطعم كنتاكي مصر',
      icon: 'restaurant',
      color: '#D4500A',
      rating: 4.5,
      latitude: 30.0626,
      longitude: 31.2497,
      category: 'مطاعم',
      deliveryTime: '~30 دقيقة',
      address: 'ميدان التحرير، القاهرة',
      isOpen: true,
      description: 'دجاج مقلي وبرجر',
    ),
    const Place(
      id: '202',
      name: 'بيتزا هت القاهرة',
      icon: 'restaurant',
      color: '#EF4444',
      rating: 4.3,
      latitude: 30.0700,
      longitude: 31.2600,
      category: 'مطاعم',
      deliveryTime: '~35 دقيقة',
      address: 'مدينة نصر، القاهرة',
      isOpen: true,
      description: 'بيتزا طازجة وعروض يومية',
    ),
    const Place(
      id: '203',
      name: 'صيدلية نواة',
      icon: 'pharmacy',
      color: '#3B82F6',
      rating: 4.6,
      latitude: 30.0580,
      longitude: 31.2300,
      category: 'صيدليات',
      deliveryTime: '~10 دقيقة',
      address: 'المهندسين، الجيزة',
      isOpen: true,
      description: 'صيدلية مجتمعية متكاملة',
    ),
    const Place(
      id: '204',
      name: 'هايبر وان',
      icon: 'supermarket',
      color: '#10B981',
      rating: 4.4,
      latitude: 30.0550,
      longitude: 31.2200,
      category: 'سوبرماركت',
      deliveryTime: '~20 دقيقة',
      address: 'التجمع الخامس، القاهرة',
      isOpen: true,
      description: 'تسوق متكامل',
    ),
    const Place(
      id: '205',
      name: 'كافيه بينتو',
      icon: 'cafe',
      color: '#8B5CF6',
      rating: 4.7,
      latitude: 30.0640,
      longitude: 31.2350,
      category: 'كافيهات',
      deliveryTime: '~15 دقيقة',
      address: 'الزمالك، القاهرة',
      isOpen: true,
      description: 'قهوة مختصة بأجواء هادئة',
    ),
    const Place(
      id: '206',
      name: 'حلواني الشرق',
      icon: 'dessert',
      color: '#EC4899',
      rating: 4.8,
      latitude: 30.0450,
      longitude: 31.2450,
      category: 'حلويات',
      deliveryTime: '~25 دقيقة',
      address: 'المعادي، القاهرة',
      isOpen: true,
      description: 'كنافة وقطايف وبسبوسة',
    ),
    const Place(
      id: '207',
      name: 'جزار الفرح',
      icon: 'restaurant',
      color: '#F59E0B',
      rating: 4.4,
      latitude: 30.0500,
      longitude: 31.2550,
      category: 'لحوم',
      deliveryTime: '~30 دقيقة',
      address: 'عين شمس، القاهرة',
      isOpen: false,
      description: 'أجود اللحوم والدواجن',
    ),
    const Place(
      id: '208',
      name: 'صيدلية العافية',
      icon: 'pharmacy',
      color: '#06B6D4',
      rating: 4.5,
      latitude: 30.0660,
      longitude: 31.2420,
      category: 'صيدليات',
      deliveryTime: '~10 دقيقة',
      address: 'شبرا، القاهرة',
      isOpen: true,
      description: 'توصيل أدوية 24 ساعة',
    ),
  ];
}

// -----------------------------------------------------------------------
// Distance utility — exposed for use across the app
// -----------------------------------------------------------------------
double calculateDistanceKm(double lat1, double lon1, double lat2, double lon2) {
  const double earthRadius = 6371; // km
  final double dLat = _toRad(lat2 - lat1);
  final double dLon = _toRad(lon2 - lon1);

  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRad(lat1)) *
          math.cos(_toRad(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final double c = 2 * math.asin(math.sqrt(a));
  return earthRadius * c;
}

double _toRad(double deg) => deg * (math.pi / 180);

String formatDistance(double km) {
  if (km < 1) {
    return '${(km * 1000).round()} م';
  }
  return '${km.toStringAsFixed(1)} كم';
}
