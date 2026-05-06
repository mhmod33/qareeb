import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';

class GooglePlacesService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';
  // Note: You need to replace this with your actual Google Places API key
  static const String _apiKey = 'AIzaSyDemoKeyForTesting'; // Replace with your actual API key
  
  // Search for nearby places
  static Future<List<Place>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    required int radius, // in meters
    String? type,
    String? keyword,
  }) async {
    try {
      final String url = '$_baseUrl/nearbysearch/json?location=$latitude,$longitude&radius=$radius&key=$_apiKey${type != null ? '&type=$type' : ''}${keyword != null ? '&keyword=$keyword' : ''}&language=ar';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          final results = data['results'] as List;
          return results.map((place) => _convertToPlace(place)).toList();
        } else {
          print('Google Places API error: ${data['status']} - ${data['error_message'] ?? 'No error message'}');
          return [];
        }
      } else {
        print('HTTP error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Exception in getNearbyPlaces: $e');
      return [];
    }
  }
  
  // Get place details
  static Future<Place?> getPlaceDetails(String placeId) async {
    try {
      final String url = '$_baseUrl/details/json?place_id=$placeId&fields=name,rating,formatted_address,geometry,types,photos,reviews&key=$_apiKey&language=ar';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          final result = data['result'];
          return _convertToPlace(result);
        } else {
          print('Google Places API error: ${data['status']} - ${data['error_message'] ?? 'No error message'}');
          return null;
        }
      } else {
        print('HTTP error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception in getPlaceDetails: $e');
      return null;
    }
  }
  
  // Convert Google Places result to our Place model
  static Place _convertToPlace(Map<String, dynamic> googlePlace) {
    final geometry = googlePlace['geometry'] as Map<String, dynamic>?;
    final location = geometry?['location'] as Map<String, dynamic>?;
    
    // Determine place category and icon
    final types = (googlePlace['types'] as List?)?.map((type) => type.toString()).toList() ?? [];
    final category = _getCategoryFromTypes(types);
    final icon = _getIconFromCategory(category);
    final color = _getColorFromCategory(category);
    
    return Place(
      id: googlePlace['place_id'] ?? '',
      name: googlePlace['name'] ?? '',
      icon: icon,
      color: color,
      rating: (googlePlace['rating'] as num?)?.toDouble() ?? 0.0,
      latitude: location?['lat']?.toDouble() ?? 0.0,
      longitude: location?['lng']?.toDouble() ?? 0.0,
      category: category,
      deliveryTime: _estimateDeliveryTime(category),
      address: googlePlace['vicinity'] ?? '',
      photos: (googlePlace['photos'] as List?)?.map((photo) => photo['photo_reference']?.toString()).where((ref) => ref != null).cast<String>().toList() ?? [],
    );
  }
  
  // Get category from Google Places types
  static String _getCategoryFromTypes(List<String> types) {
    if (types.contains('restaurant') || types.contains('food')) {
      return 'مطاعم';
    } else if (types.contains('pharmacy')) {
      return 'صيدليات';
    } else if (types.contains('supermarket') || types.contains('grocery_or_supermarket')) {
      return 'سوبرماركت';
    } else if (types.contains('cafe')) {
      return 'كافيهات';
    } else if (types.contains('bakery')) {
      return 'مخابز';
    } else if (types.contains('store')) {
      return 'متاجر';
    } else {
      return 'عام';
    }
  }
  
  // Get icon from category
  static String _getIconFromCategory(String category) {
    switch (category) {
      case 'مطاعم':
        return 'restaurant';
      case 'صيدليات':
        return 'pharmacy';
      case 'سوبرماركت':
        return 'supermarket';
      case 'كافيهات':
        return 'cafe';
      case 'مخابز':
        return 'bakery';
      case 'متاجر':
        return 'store';
      default:
        return 'store';
    }
  }
  
  // Get color from category
  static String _getColorFromCategory(String category) {
    switch (category) {
      case 'مطاعم':
        return '#D4500A';
      case 'صيدليات':
        return '#3B82F6';
      case 'سوبرماركت':
        return '#10B981';
      case 'كافيهات':
        return '#F59E0B';
      case 'مخابز':
        return '#8B5CF6';
      case 'متاجر':
        return '#6B7280';
      default:
        return '#D4500A';
    }
  }
  
  // Estimate delivery time based on category
  static String _estimateDeliveryTime(String category) {
    switch (category) {
      case 'مطاعم':
        return '~30 دقيقة';
      case 'صيدليات':
        return '~15 دقيقة';
      case 'سوبرماركت':
        return '~25 دقيقة';
      case 'كافيهات':
        return '~20 دقيقة';
      case 'مخابز':
        return '~25 دقيقة';
      case 'متاجر':
        return '~35 دقيقة';
      default:
        return '~30 دقيقة';
    }
  }
}
