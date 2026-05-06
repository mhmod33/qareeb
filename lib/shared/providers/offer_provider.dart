import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/models/offer_model.dart' as offer_model;

final offersProvider = FutureProvider<List<offer_model.Offer>>((ref) async {
  try {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return _getOffersFallback();
    }

    final firestore = FirebaseFirestore.instance;
    final snapshot = await firestore
        .collection('offers')
        .where('isActive', isEqualTo: true)
        .where('validFrom', isLessThanOrEqualTo: Timestamp.now())
        .where('validUntil', isGreaterThan: Timestamp.now())
        .orderBy('validUntil', descending: false)
        .limit(20)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return offer_model.Offer(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        placeId: data['placeId'] ?? '',
        placeName: data['placeName'] ?? '',
        placeIcon: data['placeIcon'] ?? 'store',
        placeColor: data['placeColor'] ?? '#D4500A',
        discountPercentage: (data['discountPercentage'] as num?)?.toDouble() ?? 0.0,
        discountType: data['discountType'] ?? 'percentage',
        discountValue: (data['discountValue'] as num?)?.toDouble() ?? 0.0,
        code: data['code'] ?? '',
        validFrom: (data['validFrom'] as Timestamp?)?.toDate() ?? DateTime.now(),
        validUntil: (data['validUntil'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 30)),
        minOrderAmount: (data['minOrderAmount'] as num?)?.toDouble() ?? 0.0,
        maxDiscountAmount: (data['maxDiscountAmount'] as num?)?.toDouble() ?? 1000.0,
        isActive: data['isActive'] ?? true,
        imageUrl: data['imageUrl'] ?? '',
        applicableCategories: List<String>.from(data['applicableCategories'] ?? []),
        usageLimit: data['usageLimit'] ?? 100,
        usageCount: data['usageCount'] ?? 0,
      );
    }).toList();
  } catch (e) {
    return _getOffersFallback();
  }
});

// Fallback function for offline/error scenarios
List<offer_model.Offer> _getOffersFallback() {
  return [
    offer_model.Offer(
      id: '1',
      title: 'خصم 50% على أول طلب',
      description: 'احصل على خصم 50% على أول طلب لك من أي مطعم في التطبيق',
      placeId: 'all',
      placeName: 'جميع المطاعم',
      placeIcon: 'restaurant',
      placeColor: '#D4500A',
      discountPercentage: 50.0,
      discountType: 'percentage',
      discountValue: 50.0,
      code: 'QAREEB50',
      validFrom: DateTime.now().subtract(const Duration(days: 1)),
      validUntil: DateTime.now().add(const Duration(days: 29)),
      minOrderAmount: 50.0,
      maxDiscountAmount: 100.0,
      isActive: true,
      imageUrl: '',
      applicableCategories: ['مطاعم', 'كافيهات'],
      usageLimit: 1000,
      usageCount: 250,
    ),
    offer_model.Offer(
      id: '2',
      title: 'توصيل مجاني',
      description: 'احصل على توصيل مجاني عند طلب بقيمة 100 ج.م أو أكثر',
      placeId: 'all',
      placeName: 'جميع المتاجر',
      placeIcon: 'delivery_dining',
      placeColor: '#10B981',
      discountPercentage: 0.0,
      discountType: 'fixed',
      discountValue: 15.0,
      code: 'FREEDelivery',
      validFrom: DateTime.now().subtract(const Duration(days: 3)),
      validUntil: DateTime.now().add(const Duration(days: 7)),
      minOrderAmount: 100.0,
      maxDiscountAmount: 15.0,
      isActive: true,
      imageUrl: '',
      applicableCategories: ['مطاعم', 'سوبرماركت', 'صيدليات'],
      usageLimit: 500,
      usageCount: 120,
    ),
    offer_model.Offer(
      id: '3',
      title: 'خصم 25% على الصيدليات',
      description: 'خصم 25% على جميع المنتجات الصيدلانية',
      placeId: 'pharmacy',
      placeName: 'الصيدليات',
      placeIcon: 'local_pharmacy',
      placeColor: '#3B82F6',
      discountPercentage: 25.0,
      discountType: 'percentage',
      discountValue: 25.0,
      code: 'PHARMA25',
      validFrom: DateTime.now().subtract(const Duration(days: 5)),
      validUntil: DateTime.now().add(const Duration(days: 10)),
      minOrderAmount: 30.0,
      maxDiscountAmount: 50.0,
      isActive: true,
      imageUrl: '',
      applicableCategories: ['صيدليات'],
      usageLimit: 300,
      usageCount: 80,
    ),
    offer_model.Offer(
      id: '4',
      title: 'وجبة مجانية',
      description: 'اطلب وجبتين واحصل على الثالثة مجاناً',
      placeId: 'restaurant',
      placeName: 'مطاعم مختارة',
      placeIcon: 'restaurant',
      placeColor: '#F59E0B',
      discountPercentage: 33.3,
      discountType: 'percentage',
      discountValue: 33.3,
      code: 'BOGO',
      validFrom: DateTime.now().subtract(const Duration(days: 2)),
      validUntil: DateTime.now().add(const Duration(days: 5)),
      minOrderAmount: 80.0,
      maxDiscountAmount: 60.0,
      isActive: true,
      imageUrl: '',
      applicableCategories: ['مطاعم'],
      usageLimit: 200,
      usageCount: 45,
    ),
  ];
}
