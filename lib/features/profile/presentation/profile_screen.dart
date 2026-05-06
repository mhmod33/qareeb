import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/providers/auth_provider.dart';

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

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: userAsync.when(
          data: (user) => CustomScrollView(
            slivers: [
              // Profile Header
              SliverToBoxAdapter(
                child: _buildProfileHeader(user),
              ),

              // Menu Items
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('إعدادات الحساب'),
                      const SizedBox(height: 12),
                      _buildMenuCard([
                        _MenuItem(
                          icon: Icons.person_outline,
                          title: 'تعديل الملف الشخصي',
                          subtitle: 'الاسم، رقم الجوال، الصورة',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: Icons.location_on_outlined,
                          title: 'عناويني',
                          subtitle: 'إدارة عناوين التوصيل',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: Icons.payment_outlined,
                          title: 'طرق الدفع',
                          subtitle: 'بطاقات، محفظة، كاش',
                          onTap: () {},
                        ),
                      ]),

                      const SizedBox(height: 24),
                      _buildSectionTitle('الإعدادات العامة'),
                      const SizedBox(height: 12),
                      _buildMenuCard([
                        _MenuItem(
                          icon: Icons.notifications_outlined,
                          title: 'الإشعارات',
                          subtitle: 'تخصيص إعدادات الإشعارات',
                          onTap: () {},
                          trailing: Switch(
                            value: true,
                            onChanged: (v) {},
                            activeColor: const Color(0xFFD4500A),
                          ),
                        ),
                        _MenuItem(
                          icon: Icons.dark_mode_outlined,
                          title: 'الوضع المظلم',
                          subtitle: 'تفعيل/إلغاء الوضع الليلي',
                          onTap: () {},
                          trailing: Switch(
                            value: false,
                            onChanged: (v) {},
                            activeColor: const Color(0xFFD4500A),
                          ),
                        ),
                      ]),

                      const SizedBox(height: 24),
                      _buildSectionTitle('المساعدة والدعم'),
                      const SizedBox(height: 12),
                      _buildMenuCard([
                        _MenuItem(
                          icon: Icons.help_outline,
                          title: 'الأسئلة الشائعة',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: Icons.support_agent_outlined,
                          title: 'تواصل معنا',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: Icons.privacy_tip_outlined,
                          title: 'سياسة الخصوصية',
                          onTap: () {},
                        ),
                      ]),

                      const SizedBox(height: 24),
                      _buildMenuCard([
                        _MenuItem(
                          icon: Icons.logout_outlined,
                          title: 'تسجيل الخروج',
                          color: AppColors.error,
                          onTap: () async {
                            await ref.read(authNotifierProvider.notifier).signOut();
                            if (context.mounted) {
                              context.go(AppRoutes.login);
                            }
                          },
                        ),
                      ]),

                      const SizedBox(height: 32),
                      Center(
                        child: Text(
                          'قريب v1.0.0',
                          style: textStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
          loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFFD4500A)),
          ),
          error: (_, __) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                Text(
                  'حدث خطأ ما',
                  style: textStyle(fontSize: 18, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD4500A), Color(0xFFF97316)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4500A).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.person,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Name
            Text(
              user?.displayName ?? 'مستخدم قريب',
              style: textStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),

            // Email
            Text(
              user?.email ?? 'user@example.com',
              style: textStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 20),

            // Stats Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat('الطلبات', '12'),
                  Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                  _buildStat('المفضلة', '5'),
                  Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                  _buildStat('النقاط', '350'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: textStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: textStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMenuCard(List<_MenuItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              if (index > 0)
                Divider(height: 1, indent: 70, color: AppColors.divider),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (item.color ?? const Color(0xFFD4500A)).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.icon,
                    color: item.color ?? const Color(0xFFD4500A),
                    size: 22,
                  ),
                ),
                title: Text(
                  item.title,
                  style: textStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: item.color ?? AppColors.textPrimary,
                  ),
                ),
                subtitle: item.subtitle != null
                    ? Text(
                        item.subtitle!,
                        style: textStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      )
                    : null,
                trailing: item.trailing ??
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                onTap: item.onTap,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback onTap;
  final Widget? trailing;

  _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    required this.onTap,
    this.trailing,
  });
}
