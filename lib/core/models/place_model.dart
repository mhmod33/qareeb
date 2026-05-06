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
  });
}

