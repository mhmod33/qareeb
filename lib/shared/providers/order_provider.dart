import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/models/order_model.dart' as order_model;

typedef OrderParams = String; // orderId

final orderProvider = FutureProvider.family<order_model.Order?, OrderParams>((ref, orderId) async {
  try {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return _getOrderFallback(orderId);
    }

    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('orders').doc(orderId).get();

    if (!doc.exists) {
      return null;
    }

    final data = doc.data() as Map<String, dynamic>;
    return order_model.Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      placeId: data['placeId'] ?? '',
      items: (data['items'] as List<dynamic>?)
          ?.map((item) => order_model.OrderItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      status: order_model.OrderStatus.pending,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      placeName: data['placeName'] ?? '',
      deliveryAddress: data['deliveryAddress'] ?? '',
      paymentMethod: data['paymentMethod'] ?? 'cash',
      trackingNumber: data['trackingNumber'],
      driverName: data['driverName'],
      driverPhone: data['driverPhone'],
      estimatedDeliveryTime: (data['estimatedDeliveryTime'] as Timestamp?)?.toDate(),
      driverLatitude: (data['driverLatitude'] as num?)?.toDouble(),
      driverLongitude: (data['driverLongitude'] as num?)?.toDouble(),
    );
  } catch (e) {
    return _getOrderFallback(orderId);
  }
});

final ordersProvider = FutureProvider<List<order_model.Order>>((ref) async {
  try {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return _getOrdersFallback();
    }

    final firestore = FirebaseFirestore.instance;
    final snapshot = await firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final items = (data['items'] as List<dynamic>?)
          ?.map((item) => order_model.OrderItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [];

      return order_model.Order(
        id: doc.id,
        userId: data['userId'] ?? '',
        placeId: data['placeId'] ?? '',
        placeName: data['placeName'] ?? '',
        items: items,
        subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
        deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0.0,
        tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
        total: (data['total'] as num?)?.toDouble() ?? 0.0,
        status: order_model.OrderStatus.onTheWay,
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        estimatedDeliveryTime: (data['estimatedDeliveryTime'] as Timestamp?)?.toDate(),
        deliveryAddress: data['deliveryAddress'] ?? '',
        paymentMethod: data['paymentMethod'] ?? 'cash',
        trackingNumber: data['trackingNumber'],
        driverName: data['driverName'],
        driverPhone: data['driverPhone'],
        driverLatitude: (data['driverLatitude'] as num?)?.toDouble(),
        driverLongitude: (data['driverLongitude'] as num?)?.toDouble(),
      );
    }).toList();
  } catch (e) {
    return _getOrdersFallback();
  }
});

// Fallback functions for offline/error scenarios
order_model.Order? _getOrderFallback(String orderId) {
  if (orderId == 'demo') {
    return order_model.Order(
      id: 'demo',
      userId: 'user123',
      placeId: 'place123',
      placeName: 'مطعم المدينة',
      items: [
        order_model.OrderItem(
          id: '1',
          name: 'وجبة دجاج',
          description: 'وجبة دجاج مشوية مع أرز وسلطة',
          price: 85.0,
          quantity: 2,
          imageUrl: null,
          customizations: null,
        ),
        order_model.OrderItem(
          id: '2',
          name: 'مشروب غازي',
          description: null,
          price: 8.0,
          quantity: 2,
          imageUrl: null,
          customizations: null,
        ),
      ],
      subtotal: 186.0,
      deliveryFee: 15.0,
      tax: 18.6,
      total: 219.6,
      status: order_model.OrderStatus.onTheWay,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 25)),
      deliveryAddress: 'شارع الملك فهد، حي العزيزية، المدينة المنورة',
      paymentMethod: 'cash',
      trackingNumber: 'TRK123456789',
      driverName: 'أحمد محمد',
      driverPhone: '+966501234567',
      driverLatitude: 24.5247,
      driverLongitude: 39.5692,
    );
  }
  return null;
}

List<order_model.Order> _getOrdersFallback() {
  return [
    order_model.Order(
      id: '1',
      userId: 'user123',
      placeId: 'place123',
      placeName: 'مطعم المدينة',
      items: [
        order_model.OrderItem(
          id: '1',
          name: 'وجبة دجاج',
          description: 'وجبة دجاج مشوية مع أرز وسلطة',
          price: 85.0,
          quantity: 2,
          imageUrl: null,
          customizations: null,
        ),
      ],
      subtotal: 170.0,
      deliveryFee: 15.0,
      tax: 17.0,
      total: 202.0,
      status: order_model.OrderStatus.delivered,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      estimatedDeliveryTime: DateTime.now().subtract(const Duration(days: 1)).add(const Duration(hours: 1)),
      deliveryAddress: 'شارع الملك فهد، حي العزيزية، المدينة المنورة',
      paymentMethod: 'cash',
      trackingNumber: null,
      driverName: null,
      driverPhone: null,
      driverLatitude: null,
      driverLongitude: null,
    ),
    order_model.Order(
      id: '2',
      userId: 'user123',
      placeId: 'place456',
      placeName: 'صيدلية النور',
      items: [
        order_model.OrderItem(
          id: '1',
          name: 'دواء للصداع',
          description: 'عبوة 20 قرص',
          price: 25.0,
          quantity: 1,
          imageUrl: null,
          customizations: null,
        ),
      ],
      subtotal: 25.0,
      deliveryFee: 10.0,
      tax: 2.5,
      total: 37.5,
      status: order_model.OrderStatus.onTheWay,
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 15)),
      deliveryAddress: 'شارع الأمير محمد، حي القيادة، المدينة المنورة',
      paymentMethod: 'card',
      trackingNumber: 'TRK987654321',
      driverName: 'محمد علي',
      driverPhone: '+966559876543',
      driverLatitude: 24.5237,
      driverLongitude: 39.5682,
    ),
  ];
}
