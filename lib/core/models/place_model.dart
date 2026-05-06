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
  });
}

