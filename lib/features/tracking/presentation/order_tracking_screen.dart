import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/models/order_model.dart';
import '../../../shared/providers/order_provider.dart';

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

class OrderTrackingScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  MapController? _mapController;
  Position? _currentPosition;
  Timer? _trackingTimer;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _startTracking();
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    super.dispose();
  }

  void _startTracking() {
    _trackingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // Refresh order data every 10 seconds
      ref.refresh(orderProvider(widget.orderId));
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      // Handle location error
    }
  }

  void _onMapCreated(MapController controller) {
    _mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'تتبع الطلب',
          style: textStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: () => ref.refresh(orderProvider(widget.orderId)),
          ),
        ],
      ),
      body: orderAsync.when(
        data: (order) => order != null 
            ? _buildTrackingContent(context, order)
            : _buildEmptyState(context),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFD4500A)),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                'حدث خطأ في تحميل بيانات التتبع',
                style: textStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFD4500A).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.gps_off,
                size: 60,
                color: const Color(0xFFD4500A),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'لا توجد بيانات تتبع',
              style: textStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'لم يتم العثور على بيانات التتبع لهذا الطلب',
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingContent(BuildContext context, Order order) {
    if (order.status != OrderStatus.onTheWay && order.status != OrderStatus.readyForPickup) {
      return _buildStatusOnlyView(order);
    }

    return Column(
      children: [
        // Map View
        Expanded(
          flex: 3,
          child: _buildMapView(order),
        ),

        // Tracking Details
        Expanded(
          flex: 2,
          child: _buildTrackingDetails(order),
        ),
      ],
    );
  }

  Widget _buildStatusOnlyView(Order order) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: _getStatusColor(order.status).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getStatusIcon(order.status),
                size: 60,
                color: _getStatusColor(order.status),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              order.status.displayName,
              style: textStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _getStatusColor(order.status),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'حالة الطلب الحالية',
              style: textStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildTrackingTimeline(order),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView(Order order) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentPosition != null
                ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                : const LatLng(24.5247, 39.5692),
            initialZoom: 15.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.qareeb',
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
        ),
      ),
    );
  }

  Widget _buildTrackingDetails(Order order) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping, color: const Color(0xFF10B981), size: 24),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'تفاصيل التوصيل',
                style: textStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildTrackingTimeline(order),
          if (order.driverName != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _buildDriverInfo(order),
          ],
          if (order.driverPhone != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _buildContactButton(order),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(Order order) {
    final steps = _getTrackingSteps(order.status);
    
    return Column(
      children: [
        ...steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isCompleted = step['completed'] as bool;
          final isCurrent = step['current'] as bool;
          
          return _buildTimelineStep(
            step['title'] as String,
            step['time'] as String?,
            step['icon'] as IconData,
            isCompleted,
            isCurrent,
            index < steps.length - 1,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildTimelineStep(
    String title,
    String? time,
    IconData icon,
    bool isCompleted,
    bool isCurrent,
    bool hasLine,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCompleted || isCurrent
                    ? const Color(0xFF10B981)
                    : AppColors.divider,
                shape: BoxShape.circle,
                border: isCurrent
                    ? Border.all(color: const Color(0xFF10B981), width: 3)
                    : null,
              ),
              child: Icon(
                icon,
                color: isCompleted || isCurrent ? Colors.white : AppColors.textMuted,
                size: 20,
              ),
            ),
            if (hasLine)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? const Color(0xFF10B981) : AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle(
                    fontSize: 16,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                    color: isCompleted || isCurrent
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
                if (time != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: textStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDriverInfo(Order order) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.driverName ?? 'السائق',
                  style: textStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (order.trackingNumber != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'رقم التتبع: ${order.trackingNumber}',
                    style: textStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.star,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactButton(Order order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.phone, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            'اتصل بالسائق',
            style: textStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getTrackingSteps(OrderStatus status) {
    final now = DateTime.now();
    final steps = [
      {
        'title': 'تم استلام الطلب',
        'time': _formatTime(now.subtract(const Duration(minutes: 30))),
        'icon': Icons.check_circle,
        'completed': true,
        'current': false,
      },
      {
        'title': 'قيد التحضير',
        'time': _formatTime(now.subtract(const Duration(minutes: 15))),
        'icon': Icons.restaurant,
        'completed': true,
        'current': false,
      },
    ];

    switch (status) {
      case OrderStatus.readyForPickup:
        steps.addAll([
          {
            'title': 'جاهز للتوصيل',
            'time': _formatTime(now),
            'icon': Icons.delivery_dining,
            'completed': true,
            'current': true,
          },
          {
            'title': 'في الطريق',
            'time': '',
            'icon': Icons.local_shipping,
            'completed': false,
            'current': false,
          },
          {
            'title': 'تم التوصيل',
            'time': '',
            'icon': Icons.done_all,
            'completed': false,
            'current': false,
          },
        ]);
        break;
      case OrderStatus.onTheWay:
        steps.addAll([
          {
            'title': 'جاهز للتوصيل',
            'time': _formatTime(now.subtract(const Duration(minutes: 10))),
            'icon': Icons.delivery_dining,
            'completed': true,
            'current': false,
          },
          {
            'title': 'في الطريق',
            'time': _formatTime(now),
            'icon': Icons.local_shipping,
            'completed': true,
            'current': true,
          },
          {
            'title': 'تم التوصيل',
            'time': '',
            'icon': Icons.done_all,
            'completed': false,
            'current': false,
          },
        ]);
        break;
      case OrderStatus.delivered:
        steps.addAll([
          {
            'title': 'جاهز للتوصيل',
            'time': _formatTime(now.subtract(const Duration(minutes: 25))),
            'icon': Icons.delivery_dining,
            'completed': true,
            'current': false,
          },
          {
            'title': 'في الطريق',
            'time': _formatTime(now.subtract(const Duration(minutes: 15))),
            'icon': Icons.local_shipping,
            'completed': true,
            'current': false,
          },
          {
            'title': 'تم التوصيل',
            'time': _formatTime(now),
            'icon': Icons.done_all,
            'completed': true,
            'current': false,
          },
        ]);
        break;
      default:
        steps.addAll([
          {
            'title': 'جاهز للتوصيل',
            'time': '',
            'icon': Icons.delivery_dining,
            'completed': false,
            'current': false,
          },
          {
            'title': 'في الطريق',
            'time': '',
            'icon': Icons.local_shipping,
            'completed': false,
            'current': false,
          },
          {
            'title': 'تم التوصيل',
            'time': '',
            'icon': Icons.done_all,
            'completed': false,
            'current': false,
          },
        ]);
    }

    return steps;
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return const Color(0xFFF59E0B);
      case OrderStatus.confirmed:
        return const Color(0xFF3B82F6);
      case OrderStatus.preparing:
        return const Color(0xFF8B5CF6);
      case OrderStatus.readyForPickup:
        return const Color(0xFF06B6D4);
      case OrderStatus.onTheWay:
        return const Color(0xFF10B981);
      case OrderStatus.delivered:
        return const Color(0xFF10B981);
      case OrderStatus.cancelled:
        return const Color(0xFFEF4444);
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending;
      case OrderStatus.confirmed:
        return Icons.check_circle;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.readyForPickup:
        return Icons.delivery_dining;
      case OrderStatus.onTheWay:
        return Icons.local_shipping;
      case OrderStatus.delivered:
        return Icons.done_all;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
