// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'offer_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Offer _$OfferFromJson(Map<String, dynamic> json) {
  return _Offer.fromJson(json);
}

/// @nodoc
mixin _$Offer {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get placeId => throw _privateConstructorUsedError;
  String get placeName => throw _privateConstructorUsedError;
  String get placeIcon => throw _privateConstructorUsedError;
  String get placeColor => throw _privateConstructorUsedError;
  double get discountPercentage => throw _privateConstructorUsedError;
  String get discountType =>
      throw _privateConstructorUsedError; // 'percentage' or 'fixed'
  double get discountValue => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError;
  DateTime get validFrom => throw _privateConstructorUsedError;
  DateTime get validUntil => throw _privateConstructorUsedError;
  double get minOrderAmount => throw _privateConstructorUsedError;
  double get maxDiscountAmount => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  String get imageUrl => throw _privateConstructorUsedError;
  List<String> get applicableCategories => throw _privateConstructorUsedError;
  int get usageLimit => throw _privateConstructorUsedError;
  int get usageCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $OfferCopyWith<Offer> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OfferCopyWith<$Res> {
  factory $OfferCopyWith(Offer value, $Res Function(Offer) then) =
      _$OfferCopyWithImpl<$Res, Offer>;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String placeId,
      String placeName,
      String placeIcon,
      String placeColor,
      double discountPercentage,
      String discountType,
      double discountValue,
      String code,
      DateTime validFrom,
      DateTime validUntil,
      double minOrderAmount,
      double maxDiscountAmount,
      bool isActive,
      String imageUrl,
      List<String> applicableCategories,
      int usageLimit,
      int usageCount});
}

/// @nodoc
class _$OfferCopyWithImpl<$Res, $Val extends Offer>
    implements $OfferCopyWith<$Res> {
  _$OfferCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? placeId = null,
    Object? placeName = null,
    Object? placeIcon = null,
    Object? placeColor = null,
    Object? discountPercentage = null,
    Object? discountType = null,
    Object? discountValue = null,
    Object? code = null,
    Object? validFrom = null,
    Object? validUntil = null,
    Object? minOrderAmount = null,
    Object? maxDiscountAmount = null,
    Object? isActive = null,
    Object? imageUrl = null,
    Object? applicableCategories = null,
    Object? usageLimit = null,
    Object? usageCount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      placeId: null == placeId
          ? _value.placeId
          : placeId // ignore: cast_nullable_to_non_nullable
              as String,
      placeName: null == placeName
          ? _value.placeName
          : placeName // ignore: cast_nullable_to_non_nullable
              as String,
      placeIcon: null == placeIcon
          ? _value.placeIcon
          : placeIcon // ignore: cast_nullable_to_non_nullable
              as String,
      placeColor: null == placeColor
          ? _value.placeColor
          : placeColor // ignore: cast_nullable_to_non_nullable
              as String,
      discountPercentage: null == discountPercentage
          ? _value.discountPercentage
          : discountPercentage // ignore: cast_nullable_to_non_nullable
              as double,
      discountType: null == discountType
          ? _value.discountType
          : discountType // ignore: cast_nullable_to_non_nullable
              as String,
      discountValue: null == discountValue
          ? _value.discountValue
          : discountValue // ignore: cast_nullable_to_non_nullable
              as double,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      validFrom: null == validFrom
          ? _value.validFrom
          : validFrom // ignore: cast_nullable_to_non_nullable
              as DateTime,
      validUntil: null == validUntil
          ? _value.validUntil
          : validUntil // ignore: cast_nullable_to_non_nullable
              as DateTime,
      minOrderAmount: null == minOrderAmount
          ? _value.minOrderAmount
          : minOrderAmount // ignore: cast_nullable_to_non_nullable
              as double,
      maxDiscountAmount: null == maxDiscountAmount
          ? _value.maxDiscountAmount
          : maxDiscountAmount // ignore: cast_nullable_to_non_nullable
              as double,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      imageUrl: null == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      applicableCategories: null == applicableCategories
          ? _value.applicableCategories
          : applicableCategories // ignore: cast_nullable_to_non_nullable
              as List<String>,
      usageLimit: null == usageLimit
          ? _value.usageLimit
          : usageLimit // ignore: cast_nullable_to_non_nullable
              as int,
      usageCount: null == usageCount
          ? _value.usageCount
          : usageCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OfferImplCopyWith<$Res> implements $OfferCopyWith<$Res> {
  factory _$$OfferImplCopyWith(
          _$OfferImpl value, $Res Function(_$OfferImpl) then) =
      __$$OfferImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String placeId,
      String placeName,
      String placeIcon,
      String placeColor,
      double discountPercentage,
      String discountType,
      double discountValue,
      String code,
      DateTime validFrom,
      DateTime validUntil,
      double minOrderAmount,
      double maxDiscountAmount,
      bool isActive,
      String imageUrl,
      List<String> applicableCategories,
      int usageLimit,
      int usageCount});
}

/// @nodoc
class __$$OfferImplCopyWithImpl<$Res>
    extends _$OfferCopyWithImpl<$Res, _$OfferImpl>
    implements _$$OfferImplCopyWith<$Res> {
  __$$OfferImplCopyWithImpl(
      _$OfferImpl _value, $Res Function(_$OfferImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? placeId = null,
    Object? placeName = null,
    Object? placeIcon = null,
    Object? placeColor = null,
    Object? discountPercentage = null,
    Object? discountType = null,
    Object? discountValue = null,
    Object? code = null,
    Object? validFrom = null,
    Object? validUntil = null,
    Object? minOrderAmount = null,
    Object? maxDiscountAmount = null,
    Object? isActive = null,
    Object? imageUrl = null,
    Object? applicableCategories = null,
    Object? usageLimit = null,
    Object? usageCount = null,
  }) {
    return _then(_$OfferImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      placeId: null == placeId
          ? _value.placeId
          : placeId // ignore: cast_nullable_to_non_nullable
              as String,
      placeName: null == placeName
          ? _value.placeName
          : placeName // ignore: cast_nullable_to_non_nullable
              as String,
      placeIcon: null == placeIcon
          ? _value.placeIcon
          : placeIcon // ignore: cast_nullable_to_non_nullable
              as String,
      placeColor: null == placeColor
          ? _value.placeColor
          : placeColor // ignore: cast_nullable_to_non_nullable
              as String,
      discountPercentage: null == discountPercentage
          ? _value.discountPercentage
          : discountPercentage // ignore: cast_nullable_to_non_nullable
              as double,
      discountType: null == discountType
          ? _value.discountType
          : discountType // ignore: cast_nullable_to_non_nullable
              as String,
      discountValue: null == discountValue
          ? _value.discountValue
          : discountValue // ignore: cast_nullable_to_non_nullable
              as double,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      validFrom: null == validFrom
          ? _value.validFrom
          : validFrom // ignore: cast_nullable_to_non_nullable
              as DateTime,
      validUntil: null == validUntil
          ? _value.validUntil
          : validUntil // ignore: cast_nullable_to_non_nullable
              as DateTime,
      minOrderAmount: null == minOrderAmount
          ? _value.minOrderAmount
          : minOrderAmount // ignore: cast_nullable_to_non_nullable
              as double,
      maxDiscountAmount: null == maxDiscountAmount
          ? _value.maxDiscountAmount
          : maxDiscountAmount // ignore: cast_nullable_to_non_nullable
              as double,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      imageUrl: null == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      applicableCategories: null == applicableCategories
          ? _value._applicableCategories
          : applicableCategories // ignore: cast_nullable_to_non_nullable
              as List<String>,
      usageLimit: null == usageLimit
          ? _value.usageLimit
          : usageLimit // ignore: cast_nullable_to_non_nullable
              as int,
      usageCount: null == usageCount
          ? _value.usageCount
          : usageCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OfferImpl implements _Offer {
  const _$OfferImpl(
      {required this.id,
      required this.title,
      required this.description,
      required this.placeId,
      required this.placeName,
      required this.placeIcon,
      required this.placeColor,
      required this.discountPercentage,
      required this.discountType,
      required this.discountValue,
      required this.code,
      required this.validFrom,
      required this.validUntil,
      required this.minOrderAmount,
      required this.maxDiscountAmount,
      required this.isActive,
      required this.imageUrl,
      required final List<String> applicableCategories,
      required this.usageLimit,
      required this.usageCount})
      : _applicableCategories = applicableCategories;

  factory _$OfferImpl.fromJson(Map<String, dynamic> json) =>
      _$$OfferImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final String placeId;
  @override
  final String placeName;
  @override
  final String placeIcon;
  @override
  final String placeColor;
  @override
  final double discountPercentage;
  @override
  final String discountType;
// 'percentage' or 'fixed'
  @override
  final double discountValue;
  @override
  final String code;
  @override
  final DateTime validFrom;
  @override
  final DateTime validUntil;
  @override
  final double minOrderAmount;
  @override
  final double maxDiscountAmount;
  @override
  final bool isActive;
  @override
  final String imageUrl;
  final List<String> _applicableCategories;
  @override
  List<String> get applicableCategories {
    if (_applicableCategories is EqualUnmodifiableListView)
      return _applicableCategories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_applicableCategories);
  }

  @override
  final int usageLimit;
  @override
  final int usageCount;

  @override
  String toString() {
    return 'Offer(id: $id, title: $title, description: $description, placeId: $placeId, placeName: $placeName, placeIcon: $placeIcon, placeColor: $placeColor, discountPercentage: $discountPercentage, discountType: $discountType, discountValue: $discountValue, code: $code, validFrom: $validFrom, validUntil: $validUntil, minOrderAmount: $minOrderAmount, maxDiscountAmount: $maxDiscountAmount, isActive: $isActive, imageUrl: $imageUrl, applicableCategories: $applicableCategories, usageLimit: $usageLimit, usageCount: $usageCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OfferImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.placeId, placeId) || other.placeId == placeId) &&
            (identical(other.placeName, placeName) ||
                other.placeName == placeName) &&
            (identical(other.placeIcon, placeIcon) ||
                other.placeIcon == placeIcon) &&
            (identical(other.placeColor, placeColor) ||
                other.placeColor == placeColor) &&
            (identical(other.discountPercentage, discountPercentage) ||
                other.discountPercentage == discountPercentage) &&
            (identical(other.discountType, discountType) ||
                other.discountType == discountType) &&
            (identical(other.discountValue, discountValue) ||
                other.discountValue == discountValue) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.validFrom, validFrom) ||
                other.validFrom == validFrom) &&
            (identical(other.validUntil, validUntil) ||
                other.validUntil == validUntil) &&
            (identical(other.minOrderAmount, minOrderAmount) ||
                other.minOrderAmount == minOrderAmount) &&
            (identical(other.maxDiscountAmount, maxDiscountAmount) ||
                other.maxDiscountAmount == maxDiscountAmount) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            const DeepCollectionEquality()
                .equals(other._applicableCategories, _applicableCategories) &&
            (identical(other.usageLimit, usageLimit) ||
                other.usageLimit == usageLimit) &&
            (identical(other.usageCount, usageCount) ||
                other.usageCount == usageCount));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        title,
        description,
        placeId,
        placeName,
        placeIcon,
        placeColor,
        discountPercentage,
        discountType,
        discountValue,
        code,
        validFrom,
        validUntil,
        minOrderAmount,
        maxDiscountAmount,
        isActive,
        imageUrl,
        const DeepCollectionEquality().hash(_applicableCategories),
        usageLimit,
        usageCount
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$OfferImplCopyWith<_$OfferImpl> get copyWith =>
      __$$OfferImplCopyWithImpl<_$OfferImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OfferImplToJson(
      this,
    );
  }
}

abstract class _Offer implements Offer {
  const factory _Offer(
      {required final String id,
      required final String title,
      required final String description,
      required final String placeId,
      required final String placeName,
      required final String placeIcon,
      required final String placeColor,
      required final double discountPercentage,
      required final String discountType,
      required final double discountValue,
      required final String code,
      required final DateTime validFrom,
      required final DateTime validUntil,
      required final double minOrderAmount,
      required final double maxDiscountAmount,
      required final bool isActive,
      required final String imageUrl,
      required final List<String> applicableCategories,
      required final int usageLimit,
      required final int usageCount}) = _$OfferImpl;

  factory _Offer.fromJson(Map<String, dynamic> json) = _$OfferImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  String get placeId;
  @override
  String get placeName;
  @override
  String get placeIcon;
  @override
  String get placeColor;
  @override
  double get discountPercentage;
  @override
  String get discountType;
  @override // 'percentage' or 'fixed'
  double get discountValue;
  @override
  String get code;
  @override
  DateTime get validFrom;
  @override
  DateTime get validUntil;
  @override
  double get minOrderAmount;
  @override
  double get maxDiscountAmount;
  @override
  bool get isActive;
  @override
  String get imageUrl;
  @override
  List<String> get applicableCategories;
  @override
  int get usageLimit;
  @override
  int get usageCount;
  @override
  @JsonKey(ignore: true)
  _$$OfferImplCopyWith<_$OfferImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
