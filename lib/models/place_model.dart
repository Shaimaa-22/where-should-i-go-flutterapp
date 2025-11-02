class Place {
  final String name;
  final String address;
  final double rating;
  final String type;
  final double latitude;
  final double longitude;
  final String? photoUrl;
  final bool isOpen;

  Place({
    required this.name,
    required this.address,
    required this.rating,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
    this.isOpen = true,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      name: json['name'] ?? 'Unknown',
      address: json['vicinity'] ?? json['formatted_address'] ?? 'No address',
      rating: (json['rating'] ?? 0.0).toDouble(),
      type: json['types']?[0] ?? 'place',
      latitude: json['geometry']['location']['lat'],
      longitude: json['geometry']['location']['lng'],
      photoUrl: json['photos']?[0]?['photo_reference'],
      isOpen: json['opening_hours']?['open_now'] ?? true,
    );
  }
}
