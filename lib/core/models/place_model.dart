class Place {
  final String id;
  final String name;
  final String icon;
  final String color;
  final double rating;
  final double latitude;
  final double longitude;
  final String category;
  final String deliveryTime;
  final String? address;
  final List<String>? photos;
  final bool isOpen;
  final String? phoneNumber;
  final String? website;
  final double? distance; // in km
  final String? description;

  const Place({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.rating,
    required this.latitude,
    required this.longitude,
    this.category = 'عام',
    this.deliveryTime = '~25 دقيقة',
    this.address,
    this.photos,
    this.isOpen = true,
    this.phoneNumber,
    this.website,
    this.distance,
    this.description,
  });

  Place copyWith({double? distance}) {
    return Place(
      id: id,
      name: name,
      icon: icon,
      color: color,
      rating: rating,
      latitude: latitude,
      longitude: longitude,
      category: category,
      deliveryTime: deliveryTime,
      address: address,
      photos: photos,
      isOpen: isOpen,
      phoneNumber: phoneNumber,
      website: website,
      distance: distance ?? this.distance,
      description: description,
    );
  }
}
