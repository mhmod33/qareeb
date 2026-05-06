import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

@freezed
class Order with _$Order {
  const factory Order({
    required String id,
    required String userId,
    required String placeId,
    required String placeName,
    required List<OrderItem> items,
    required double subtotal,
    required double deliveryFee,
    required double tax,
    required double total,
    required OrderStatus status,
    required DateTime createdAt,
    required DateTime? estimatedDeliveryTime,
    required String deliveryAddress,
    required String paymentMethod,
    String? trackingNumber,
    String? driverName,
    String? driverPhone,
    double? driverLatitude,
    double? driverLongitude,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

@freezed
class OrderItem with _$OrderItem {
  const factory OrderItem({
    required String id,
    required String name,
    required String? description,
    required double price,
    required int quantity,
    required String? imageUrl,
    required Map<String, dynamic>? customizations,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);
}

enum OrderStatus {
  pending('قيد الانتظار'),
  confirmed('مؤكد'),
  preparing('قيد التحضير'),
  readyForPickup('جاهز للتوصيل'),
  onTheWay('في الطريق'),
  delivered('تم التوصيل'),
  cancelled('ملغي');

  const OrderStatus(this.displayName);
  final String displayName;
}

class OrderStatusUtils {
  static OrderStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'preparing':
        return OrderStatus.preparing;
      case 'ready_for_pickup':
        return OrderStatus.readyForPickup;
      case 'on_the_way':
        return OrderStatus.onTheWay;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  static String toJson(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.confirmed:
        return 'confirmed';
      case OrderStatus.preparing:
        return 'preparing';
      case OrderStatus.readyForPickup:
        return 'ready_for_pickup';
      case OrderStatus.onTheWay:
        return 'on_the_way';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }
}
