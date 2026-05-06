import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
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
  MaplibreMapController? _mapController;
  Position? _currentPosition;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      await _getCurrentLocation();
    } else {
      setState(() {
        _errorMessage = 'يجب السماح بالوصول للموقع لعرض الأماكن القريبة';
        _isLoading = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر الحصول على الموقع الحالي';
        _isLoading = false;
      });
    }
  }

  void _onMapCreated(MaplibreMapController controller) {
    _mapController = controller;
    // Markers will be added when data is available
  }

  void _addMarkers(List<Place> places) async {
    if (_mapController == null) return;

    // Add custom markers for each place
    for (final place in places) {
      // Create a custom symbol with place icon
      await _mapController!.addSymbol(
        SymbolOptions(
          geometry: LatLng(place.latitude, place.longitude),
          iconImage: 'custom-marker',
          iconSize: 1.5,
          iconOffset: const Offset(0, -20),
          textField: place.name,
          textSize: 12.0,
          textAnchor: 'top',
          textOffset: const Offset(0, 2),
          textColor: '#1C1107',
          textHaloColor: '#FFFFFF',
          textHaloWidth: 1.0,
        ),
      );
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
    final placesAsync = ref.watch(nearbyPlacesProvider({
      'latitude': _currentPosition?.latitude ?? 24.5247,
      'longitude': _currentPosition?.longitude ?? 39.5692,
      'radius': 5.0,
    }));

    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: const Color(0xFFD4500A),
              strokeWidth: 3,
            ),
            const SizedBox(height: 16),
            Text(
              'جاري تحميل الخريطة...',
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: AppColors.error,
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _requestLocationPermission,
              icon: const Icon(Icons.refresh),
              label: Text(
                'إعادة المحاولة',
                style: textStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4500A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return placesAsync.when(
      data: (places) {
        // Add markers when map is ready and data is available
        if (_mapController != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _addMarkers(places);
          });
        }

        // Actual MapLibre GL implementation
        return MaplibreMap(
          styleString: 'https://api.maptiler.com/maps/streets-v2/style.json?key=get_your_own_api_key',
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: _currentPosition != null
                ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                : const LatLng(24.5247, 39.5692), // Medina coordinates
            zoom: 14.0,
          ),
          myLocationEnabled: true,
          compassEnabled: true,
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(
          color: const Color(0xFFD4500A),
          strokeWidth: 3,
        ),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'حدث خطأ في تحميل الأماكن',
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyPlacesListWithDatabase() {
    final placesAsync = ref.watch(nearbyPlacesProvider({
      'latitude': _currentPosition?.latitude ?? 24.5247,
      'longitude': _currentPosition?.longitude ?? 39.5692,
      'radius': 5.0,
    }));

    return Container(
      height: 200,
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
            child: placesAsync.when(
              data: (places) => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: places.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final place = places[index];
                  return _buildPlaceCardFromDatabase(place);
                },
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFD4500A),
                ),
              ),
              error: (_, __) => Center(
                child: Text(
                  'حدث خطأ في تحميل الأماكن',
                  style: textStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm), // Reduced from md to sm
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
              height: 70,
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
                  size: 32,
                ),
              ),
            ),

            // Place Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: textStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 14,
                        color: const Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${place.rating}',
                        style: textStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: placeColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 14,
                          color: placeColor,
                        ),
                      ),
                    ],
                  ),
                ],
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
