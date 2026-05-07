import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/providers/place_provider.dart';
import '../../../core/models/place_model.dart';

// IBM Plex Sans Arabic font helper
textStyle({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
  double? height,
  List<Shadow>? shadows,
}) => GoogleFonts.ibmPlexSansArabic(
  fontSize: fontSize,
  fontWeight: fontWeight,
  color: color,
  letterSpacing: letterSpacing,
  height: height,
  shadows: shadows,
);

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  MapController? _mapController;
  Position? _currentPosition;
  bool _isLoading = true;
  String? _errorMessage;
  List<Marker> _markers = [];

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _useFallbackLocation('خدمة الموقع غير مفعلة');
        return;
      }

      // Request location permission
      var status = await Permission.location.request();
      
      if (status.isGranted) {
        await _getCurrentLocation();
      } else if (status.isPermanentlyDenied) {
        _useFallbackLocation('تم رفض إذن الموقع بشكل دائم');
      } else {
        _useFallbackLocation('لم يتم منح إذن الموقع');
      }
    } catch (e) {
      _useFallbackLocation('حدث خطأ أثناء طلب إذن الموقع');
    }
  }

  void _useFallbackLocation(String reason) {
    // Use Medina as default location
    final defaultPosition = Position(
      latitude: 24.5247,
      longitude: 39.5692,
      timestamp: DateTime.now(),
      accuracy: 100.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
    
    setState(() {
      _currentPosition = defaultPosition;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Set a timeout to prevent infinite loading
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      setState(() {
        _currentPosition = position;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      // Use fallback location if getting current location fails
      _useFallbackLocation('فشل الحصول على الموقع الحالي');
    }
  }

  void _onMapCreated(MapController controller) {
    _mapController = controller;
    // Add markers when map is created
    _addMarkers();
  }

  void _addMarkers() {
    final places = _getFallbackPlaces();
    _updateMarkersWithPlaces(places);
  }

  void _updateMarkersWithPlaces(List<Place> places) {
    final List<Marker> newMarkers = [];
    
    for (final place in places) {
      newMarkers.add(
        Marker(
          point: LatLng(place.latitude, place.longitude),
          width: 40,
          height: 40,
          child: _buildMarkerWidget(place),
        ),
      );
    }
    
    setState(() {
      _markers = newMarkers;
    });
  }

  Widget _buildMarkerWidget(Place place) {
    Color markerColor = _parseColor(place.color);
    IconData iconData = _getIconData(place.icon);
    
    return Container(
      decoration: BoxDecoration(
        color: markerColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        iconData,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'restaurant':
        return Icons.restaurant;
      case 'pharmacy':
        return Icons.local_pharmacy;
      case 'supermarket':
        return Icons.shopping_basket;
      case 'cafe':
        return Icons.local_cafe;
      case 'dessert':
        return Icons.cake;
      default:
        return Icons.store;
    }
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFFD4500A); // Default color
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Map or Loading/Error with database integration
            Expanded(
              child: _buildMapContentWithDatabase(),
            ),

            // Nearby Places List
            _buildNearbyPlacesListWithDatabase(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _getCurrentLocation,
        backgroundColor: const Color(0xFFD4500A),
        child: const Icon(Icons.my_location, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4500A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.map,
                  color: Color(0xFFD4500A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الأماكن القريبة',
                      style: textStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اكتشف المتاجر والمطاعم حولك',
                      style: textStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_currentPosition != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Color(0xFF10B981),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'موقعك: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}',
                    style: textStyle(
                      fontSize: 12,
                      color: const Color(0xFF10B981),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Filter Chips
          _buildFilterChips(),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'label': 'الكل', 'icon': Icons.apps, 'color': const Color(0xFFD4500A)},
      {'label': 'مطاعم', 'icon': Icons.restaurant, 'color': const Color(0xFFD4500A)},
      {'label': 'صيدليات', 'icon': Icons.local_pharmacy, 'color': const Color(0xFF10B981)},
      {'label': 'سوبرماركت', 'icon': Icons.shopping_basket, 'color': const Color(0xFFF59E0B)},
      {'label': 'كافيهات', 'icon': Icons.local_cafe, 'color': const Color(0xFF8B5CF6)},
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: filter['color'] as Color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  filter['icon'] as IconData,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  filter['label'] as String,
                  style: textStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMapContentWithDatabase() {
    // Show error state if there's an error
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: const Color(0xFFD4500A),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isLoading = true;
                });
                _requestLocationPermission();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4500A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'إعادة المحاولة',
                style: textStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Show loading state while getting location
    if (_currentPosition == null || _isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: const Color(0xFFD4500A)),
            const SizedBox(height: 16),
            Text(
              'جاري تحديد موقعك...',
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    // Watch for nearby places data
    final nearbyPlacesAsync = ref.watch(nearbyPlacesProvider((
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      radius: 5.0,
      category: null,
    )));

    return nearbyPlacesAsync.when(
      loading: () => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: const Color(0xFFD4500A)),
            const SizedBox(height: 16),
            Text(
              'جاري تحميل الأماكن القريبة...',
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      error: (error, stack) {
        // Fallback to FlutterMap with default markers on error
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _addMarkers();
        });
        
        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            initialZoom: 14.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.qareeb',
            ),
            MarkerLayer(
              markers: _markers,
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  'OpenStreetMap contributors',
                  textStyle: textStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        );
      },
      data: (places) {
        // Update markers with real data
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateMarkersWithPlaces(places);
        });
        
        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            initialZoom: 14.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.qareeb',
            ),
            MarkerLayer(
              markers: _markers,
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  'OpenStreetMap contributors',
                  textStyle: textStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  List<Place> _getFallbackPlaces() {
    final latitude = _currentPosition?.latitude ?? 24.5247;
    final longitude = _currentPosition?.longitude ?? 39.5692;
    
    return [
      Place(
        id: '1',
        name: 'مطعم قريب',
        icon: 'restaurant',
        color: '#D4500A',
        rating: 4.6,
        latitude: latitude + 0.002,
        longitude: longitude + 0.002,
        category: 'مطاعم',
        deliveryTime: '~30 دقيقة',
      ),
      Place(
        id: '2',
        name: 'صيدلية قريبة',
        icon: 'pharmacy',
        color: '#3B82F6',
        rating: 4.3,
        latitude: latitude - 0.002,
        longitude: longitude + 0.001,
        category: 'صيدليات',
        deliveryTime: '~15 دقيقة',
      ),
      Place(
        id: '3',
        name: 'سوبرماركت',
        icon: 'supermarket',
        color: '#10B981',
        rating: 4.4,
        latitude: latitude + 0.001,
        longitude: longitude - 0.002,
        category: 'سوبرماركت',
        deliveryTime: '~25 دقيقة',
      ),
    ];
  }

  Widget _buildNearbyPlacesListWithDatabase() {
    if (_errorMessage != null) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            'تأكد من تفعيل خدمة الموقع',
            style: textStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    if (_currentPosition == null || _isLoading) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Center(
          child: CircularProgressIndicator(color: const Color(0xFFD4500A)),
        ),
      );
    }

    // Watch for nearby places data
    final nearbyPlacesAsync = ref.watch(nearbyPlacesProvider((
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      radius: 5.0,
      category: null,
    )));

    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'أماكن قريبة منك',
                  style: textStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'عرض الكل',
                    style: textStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFD4500A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: nearbyPlacesAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: const Color(0xFFD4500A)),
              ),
              error: (error, stack) {
                // Fallback to default places on error
                final places = _getFallbackPlaces();
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: places.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return _buildPlaceCardFromDatabase(place);
                  },
                );
              },
              data: (places) {
                if (places.isEmpty) {
                  return Center(
                    child: Text(
                      'لا توجد أماكن قريبة',
                      style: textStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }
                
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: places.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return _buildPlaceCardFromDatabase(place);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  Widget _buildPlaceCardFromDatabase(Place place) {
    // Helper function to get icon data from string
    IconData _getIconData(String iconName) {
      switch (iconName.toLowerCase()) {
        case 'restaurant':
          return Icons.restaurant;
        case 'pharmacy':
          return Icons.local_pharmacy;
        case 'supermarket':
          return Icons.shopping_basket;
        case 'cafe':
          return Icons.local_cafe;
        case 'dessert':
          return Icons.cake;
        default:
          return Icons.store;
      }
    }

    // Helper function to parse color from hex string
    Color _parseColor(String colorString) {
      try {
        return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
      } catch (e) {
        return const Color(0xFFD4500A); // Default color
      }
    }

    final iconData = _getIconData(place.icon);
    final placeColor = _parseColor(place.color);

    return GestureDetector(
      onTap: () {
        GoRouter.of(context).push('${AppRoutes.placeDetails}/${place.id}');
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Place Icon/Color header
            Container(
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    placeColor.withOpacity(0.8),
                    placeColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Center(
                child: Icon(
                  iconData,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),

            // Place Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        place.name,
                        style: textStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Flexible(
                      child: Row(
                        children: [
                          Icon(
                            Icons.star,
                            size: 12,
                            color: const Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              '${place.rating}',
                              style: textStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: placeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.arrow_forward,
                              size: 12,
                              color: placeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NearbyPlace {
  final String id;
  final String name;
  final String type;
  final double latitude;
  final double longitude;
  final double rating;
  final IconData icon;
  final Color color;

  NearbyPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.icon,
    required this.color,
  });
}
