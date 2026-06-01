class DoctorModel {
  final String name;
  final String address;
  final double rating;
  final double latitude;
  final double longitude;

  DoctorModel({
    required this.name,
    required this.address,
    required this.rating,
    required this.latitude,
    required this.longitude,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    // Parse 'displayName' which is a LocalizedText object in Google Places API (New)
    final displayNameMap = map['displayName'] as Map<String, dynamic>?;
    final parsedName = displayNameMap?['text'] ?? 'Unknown Doctor/Hospital';

    // Parse 'formattedAddress'
    final parsedAddress = map['formattedAddress'] ?? 'No address available';

    // Parse 'rating'
    final parsedRating = (map['rating'] as num?)?.toDouble() ?? 0.0;

    // Parse 'location' coordinates
    final locationMap = map['location'] as Map<String, dynamic>?;
    final parsedLatitude = (locationMap?['latitude'] as num?)?.toDouble() ?? 0.0;
    final parsedLongitude = (locationMap?['longitude'] as num?)?.toDouble() ?? 0.0;

    return DoctorModel(
      name: parsedName,
      address: parsedAddress,
      rating: parsedRating,
      latitude: parsedLatitude,
      longitude: parsedLongitude,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
