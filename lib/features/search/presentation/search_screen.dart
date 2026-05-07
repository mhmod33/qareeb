import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/models/place_model.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/providers/place_provider.dart';
import '../../../core/services/google_places_service.dart';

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

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<Place> _searchResults = [];
  bool _isSearching = false;
  String _selectedCategory = 'الكل';

  final List<String> _categories = [
    'الكل',
    'مطاعم',
    'صيدليات',
    'سوبرماركت',
    'كافيهات',
    'مخابز',
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      // For now, use fallback search. Later integrate with Google Places API
      final results = await _searchPlacesFallback(query, _selectedCategory);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
    }
  }

  Future<List<Place>> _searchPlacesFallback(String query, String category) async {
    // Simulate search delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Get all fallback places
    final allPlaces = _getAllFallbackPlaces();
    
    // Filter based on query and category
    return allPlaces.where((place) {
      final matchesQuery = place.name.toLowerCase().contains(query.toLowerCase()) ||
                          place.category.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'الكل' || place.category == category;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  List<Place> _getAllFallbackPlaces() {
    return [
      const Place(
        id: '1',
        name: 'مطعم المدينة',
        icon: 'restaurant',
        color: '#D4500A',
        rating: 4.7,
        latitude: 24.5247,
        longitude: 39.5692,
        category: 'مطاعم',
        deliveryTime: '~30 دقيقة',
      ),
      const Place(
        id: '2',
        name: 'صيدلية النور',
        icon: 'pharmacy',
        color: '#3B82F6',
        rating: 4.5,
        latitude: 24.5237,
        longitude: 39.5682,
        category: 'صيدليات',
        deliveryTime: '~15 دقيقة',
      ),
      const Place(
        id: '3',
        name: 'سوق الخير',
        icon: 'supermarket',
        color: '#10B981',
        rating: 4.4,
        latitude: 24.5257,
        longitude: 39.5672,
        category: 'سوبرماركت',
        deliveryTime: '~25 دقيقة',
      ),
      const Place(
        id: '4',
        name: 'كافيه لافا',
        icon: 'cafe',
        color: '#F59E0B',
        rating: 4.2,
        latitude: 24.5262,
        longitude: 39.5710,
        category: 'كافيهات',
        deliveryTime: '~20 دقيقة',
      ),
      const Place(
        id: '5',
        name: 'مخبز السلام',
        icon: 'bakery',
        color: '#8B5CF6',
        rating: 4.6,
        latitude: 24.5227,
        longitude: 39.5702,
        category: 'مخابز',
        deliveryTime: '~25 دقيقة',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Search Header
            _buildSearchHeader(),
            
            // Category Filters
            _buildCategoryFilters(),
            
            // Search Results
            Expanded(
              child: _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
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
      child: Row(
        children: [
          // Back Button
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFD4500A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_forward_ios,
                color: Color(0xFFD4500A),
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          
          const SizedBox(width: AppSpacing.md),
          
          // Search Input
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _performSearch,
                decoration: InputDecoration(
                  hintText: 'ابحث عن مطعم، صيدلية، سوبرماركت...',
                  hintStyle: textStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFFD4500A),
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _performSearch('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                ),
                style: textStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
              _performSearch(_searchController.text);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFD4500A) : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: isSelected 
                    ? null 
                    : Border.all(color: AppColors.divider),
              ),
              child: Text(
                category,
                style: textStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFD4500A)),
      );
    }

    if (_searchController.text.isEmpty) {
      return _buildEmptySearchState();
    }

    if (_searchResults.isEmpty) {
      return _buildNoResultsState();
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: _searchResults.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final place = _searchResults[index];
        return _buildPlaceResultCard(place);
      },
    );
  }

  Widget _buildEmptySearchState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFD4500A).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search,
              size: 40,
              color: Color(0xFFD4500A),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'ابحث عن الأماكن القريبة',
            style: textStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'اكتب اسم المطعم أو الصيدلية أو السوبرماركت',
            style: textStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFD4500A).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off,
              size: 40,
              color: Color(0xFFD4500A),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'لا توجد نتائج',
            style: textStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'حاول البحث بكلمات مختلفة أو تغيير الفئة',
            style: textStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceResultCard(Place place) {
    Color placeColor = _parseColor(place.color);
    IconData iconData = _getIconData(place.icon);

    return GestureDetector(
      onTap: () {
        context.push('${AppRoutes.placeDetails}/${place.id}');
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Place Icon
            Container(
              width: 50,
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
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                iconData,
                color: Colors.white,
                size: 24,
              ),
            ),
            
            const SizedBox(width: AppSpacing.md),
            
            // Place Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: textStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: placeColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          place.category,
                          style: textStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: placeColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${place.rating}',
                            style: textStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        place.deliveryTime,
                        style: textStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Arrow Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: placeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: placeColor,
              ),
            ),
          ],
        ),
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
      case 'bakery':
        return Icons.cake;
      default:
        return Icons.store;
    }
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFFD4500A);
    }
  }
}
