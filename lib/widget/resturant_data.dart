class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final String time;
  final String distance;
  final String image;
  final bool freeDelivery;
  final double? lat;
  final double? lng;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.time,
    required this.distance,
    required this.image,
    this.freeDelivery = false,
    this.lat,
    this.lng,
  });

  factory Restaurant.fromJson(Map<String, dynamic> j) {
    final minutes = j['delivery_time']?.toString() ?? '';
    return Restaurant(
      id: j['id']?.toString() ?? '',
      name: j['name']?.toString() ?? 'Restaurant',
      cuisine: j['address']?.toString() ?? '',
      rating: double.tryParse(j['rating']?.toString() ?? '') ?? 0,
      time: minutes.isEmpty ? '' : '$minutes min',
      distance: j['distance_text']?.toString() ?? '',
      image: (j['cover_photo_full_url'] ?? j['logo_full_url'] ?? '').toString(),
      freeDelivery: j['free_delivery'] == true || j['free_delivery'] == 1,
      lat: double.tryParse(j['latitude']?.toString() ?? ''),
      lng: double.tryParse(j['longitude']?.toString() ?? ''),
    );
  }
}
