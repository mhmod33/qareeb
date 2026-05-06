// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OfferImpl _$$OfferImplFromJson(Map<String, dynamic> json) => _$OfferImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      placeId: json['placeId'] as String,
      placeName: json['placeName'] as String,
      placeIcon: json['placeIcon'] as String,
      placeColor: json['placeColor'] as String,
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      discountType: json['discountType'] as String,
      discountValue: (json['discountValue'] as num).toDouble(),
      code: json['code'] as String,
      validFrom: DateTime.parse(json['validFrom'] as String),
      validUntil: DateTime.parse(json['validUntil'] as String),
      minOrderAmount: (json['minOrderAmount'] as num).toDouble(),
      maxDiscountAmount: (json['maxDiscountAmount'] as num).toDouble(),
      isActive: json['isActive'] as bool,
      imageUrl: json['imageUrl'] as String,
      applicableCategories: (json['applicableCategories'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      usageLimit: (json['usageLimit'] as num).toInt(),
      usageCount: (json['usageCount'] as num).toInt(),
    );

Map<String, dynamic> _$$OfferImplToJson(_$OfferImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'placeId': instance.placeId,
      'placeName': instance.placeName,
      'placeIcon': instance.placeIcon,
      'placeColor': instance.placeColor,
      'discountPercentage': instance.discountPercentage,
      'discountType': instance.discountType,
      'discountValue': instance.discountValue,
      'code': instance.code,
      'validFrom': instance.validFrom.toIso8601String(),
      'validUntil': instance.validUntil.toIso8601String(),
      'minOrderAmount': instance.minOrderAmount,
      'maxDiscountAmount': instance.maxDiscountAmount,
      'isActive': instance.isActive,
      'imageUrl': instance.imageUrl,
      'applicableCategories': instance.applicableCategories,
      'usageLimit': instance.usageLimit,
      'usageCount': instance.usageCount,
    };
