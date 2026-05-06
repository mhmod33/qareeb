import 'package:freezed_annotation/freezed_annotation.dart';

part 'offer_model.freezed.dart';
part 'offer_model.g.dart';

@freezed
class Offer with _$Offer {
  const factory Offer({
    required String id,
    required String title,
    required String description,
    required String placeId,
    required String placeName,
    required String placeIcon,
    required String placeColor,
    required double discountPercentage,
    required String discountType, // 'percentage' or 'fixed'
    required double discountValue,
    required String code,
    required DateTime validFrom,
    required DateTime validUntil,
    required double minOrderAmount,
    required double maxDiscountAmount,
    required bool isActive,
    required String imageUrl,
    required List<String> applicableCategories,
    required int usageLimit,
    required int usageCount,
  }) = _Offer;

  factory Offer.fromJson(Map<String, dynamic> json) => _$OfferFromJson(json);
}

class OfferUtils {
  static double calculateDiscount(Offer offer, double orderAmount) {
    if (orderAmount < offer.minOrderAmount) return 0.0;

    double discount = 0.0;
    if (offer.discountType == 'percentage') {
      discount = orderAmount * (offer.discountValue / 100);
    } else {
      discount = offer.discountValue;
    }

    // Apply maximum discount limit
    if (discount > offer.maxDiscountAmount) {
      discount = offer.maxDiscountAmount;
    }

    return discount;
  }

  static bool isOfferValid(Offer offer) {
    final now = DateTime.now();
    return now.isAfter(offer.validFrom) && 
           now.isBefore(offer.validUntil) && 
           offer.isActive && 
           offer.usageCount < offer.usageLimit;
  }

  static String getDiscountText(Offer offer) {
    if (offer.discountType == 'percentage') {
      return '${offer.discountValue.toInt()}%';
    } else {
      return '${offer.discountValue.toInt()} ج.م';
    }
  }
}
