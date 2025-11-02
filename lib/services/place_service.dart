import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PlacesService {
  static String get apiKey => dotenv.env['LOCATIONIQ_API_KEY'] ?? '';
  static const String _baseUrl = 'https://us1.locationiq.com/v1';

  Future<List<Place>> searchNearbyPlaces({
    required double latitude,
    required double longitude,
    required String mood,
    required String timeAvailable,
  }) async {
    String placeType = _getPlaceTypeFromMood(mood);
    int radius = _getRadiusFromTime(timeAvailable);

    try {
      final url = Uri.parse(
        '$_baseUrl/nearby.php?key=$apiKey&lat=$latitude&lon=$longitude&tag=$placeType&radius=$radius&format=json',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          return data
              .take(5)
              .map((json) => _parseLocationIQPlace(json, latitude, longitude))
              .toList();
        }
      }
    } catch (e) {
      print('Error fetching places: $e');
    }

    return _getMockPlaces(latitude, longitude);
  }

  Place _parseLocationIQPlace(
      Map<String, dynamic> json, double userLat, double userLng) {
    return Place(
      name: json['display_name']?.split(',')[0] ?? 'Unknown Place',
      address: json['display_name'] ?? 'No address',
      rating: 4.0 + (json['importance'] ?? 0.5) * 1.0,
      type: json['type'] ?? 'place',
      latitude: double.tryParse(json['lat']?.toString() ?? '0') ?? userLat,
      longitude: double.tryParse(json['lon']?.toString() ?? '0') ?? userLng,
      isOpen: true,
    );
  }

  String _getPlaceTypeFromMood(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return 'restaurant';
      case 'sad':
        return 'cafe';
      case 'tired':
        return 'park';
      case 'adventurous':
        return 'tourism';
      case 'stressed':
        return 'leisure';
      default:
        return 'cafe';
    }
  }

  int _getRadiusFromTime(String time) {
    if (time.contains('30')) return 1000;
    if (time.contains('1 hour')) return 2000;
    if (time.contains('2 hours')) return 5000;
    return 10000;
  }

  List<Place> _getMockPlaces(double lat, double lng) {
    return [
      Place(
        name: 'Cozy Corner Café',
        address: '123 Main Street',
        rating: 4.5,
        type: 'cafe',
        latitude: lat + 0.001,
        longitude: lng + 0.001,
        isOpen: true,
      ),
      Place(
        name: 'Green Park',
        address: '456 Park Avenue',
        rating: 4.8,
        type: 'park',
        latitude: lat + 0.002,
        longitude: lng - 0.001,
        isOpen: true,
      ),
      Place(
        name: 'The Happy Restaurant',
        address: '789 Food Street',
        rating: 4.3,
        type: 'restaurant',
        latitude: lat - 0.001,
        longitude: lng + 0.002,
        isOpen: true,
      ),
    ];
  }
}
