import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../widgets/app_bar.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../models/user_profile.dart';
import '../models/order.dart';
import 'orders_screen.dart';
import 'shipping_address_screen.dart';
import 'payment_method_screen.dart';
import 'notifications_screen.dart';
import 'edit_profile_screen.dart';
import 'splash_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseService _db = DatabaseService();

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Sign Out?', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to sign out of your StyleSphere account?',
                style: AppTextStyles.bodyMedium.copyWith(height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () async {
                    await context.read<AuthProvider>().signOut();
                    if (mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const SplashScreen()),
                        (_) => false,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  child: Text('Logout', style: AppTextStyles.button),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.inputBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  child: Text('Stay Signed In',
                      style: AppTextStyles.buttonOutline.copyWith(fontSize: 13)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'StyleSphere\n© 2024 · Private Collection',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.userId;

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: const StyleSphereAppBar(),
      body: userId == null
          // Not logged in (or auth still initialising for < 1 frame)
          ? _buildNotLoggedIn(context)
          : StreamBuilder<UserProfile?>(
              stream: _db.getUserProfile(userId),
              builder: (context, profileSnap) {
                if (profileSnap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.gold));
                }

                final profile = profileSnap.data ??
                    UserProfile(
                      id: userId,
                      name: auth.user?.displayName ?? 'StyleSphere User',
                      email: auth.user?.email ?? '',
                      phone: '',
                      profileImageUrl: '',
                    );

                // Second stream for real-time order stats
                return StreamBuilder<List<Order>>(
                  stream: _db.getOrders(userId),
                  builder: (context, ordersSnap) {
                    final orders = ordersSnap.data ?? [];
                    final orderCount = orders.length;
                    final deliveredCount =
                        orders.where((o) => o.status == OrderStatus.delivered).length;

                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          // ── Profile header ────────────────────────────────
                          Container(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                            child: Row(
                              children: [
                                // Avatar
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: AppColors.gold, width: 2),
                                  ),
                                  child: ClipOval(
                                    child: profile.profileImageUrl.isNotEmpty
                                        ? profile.profileImageUrl.startsWith('data:image')
                                            ? Image.memory(
                                                base64Decode(profile.profileImageUrl.split(',').last),
                                                fit: BoxFit.cover,
                                                width: 70,
                                                height: 70,
                                                errorBuilder: (_, _, _) => _avatarPlaceholder(),
                                              )
                                            : Image.network(
                                                profile.profileImageUrl,
                                                fit: BoxFit.cover,
                                                width: 70,
                                                height: 70,
                                                loadingBuilder: (context, child, loadingProgress) {
                                                  if (loadingProgress == null) return child;
                                                  return Container(
                                                    width: 70, height: 70,
                                                    color: AppColors.cardBg,
                                                    child: const Center(
                                                      child: SizedBox(
                                                        width: 24, height: 24,
                                                        child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                errorBuilder: (_, _, _) =>
                                                    _avatarPlaceholder(),
                                              )
                                        : _avatarPlaceholder(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              profile.name.isNotEmpty
                                                  ? profile.name
                                                  : 'User',
                                              style: AppTextStyles.headlineMedium,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => EditProfileScreen(
                                                    userProfile: profile),
                                              ),
                                            ),
                                            child: const Icon(
                                                Icons.edit_outlined,
                                                color: AppColors.gold,
                                                size: 20),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(profile.email,
                                          style: AppTextStyles.bodySmall),
                                      const SizedBox(height: 8),
                                      // ── Real stats from Firestore ──────────
                                      Row(
                                        children: [
                                          _StatChip(
                                              label: 'ORDERS',
                                              value: '$orderCount'),
                                          const SizedBox(width: 16),
                                          _StatChip(
                                              label: 'DELIVERED',
                                              value: '$deliveredCount'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Divider(color: AppColors.divider, height: 1),

                          _MenuItem(
                            icon: Icons.shopping_bag_outlined,
                            label: 'Order History',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const OrdersScreen())),
                          ),
                          _MenuItem(
                            icon: Icons.local_shipping_outlined,
                            label: 'Shipping Address',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const ShippingAddressScreen())),
                          ),
                          _MenuItem(
                            icon: Icons.credit_card_outlined,
                            label: 'Payment Method',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const PaymentMethodScreen())),
                          ),
                          _MenuItem(
                            icon: Icons.notifications_outlined,
                            label: 'Notifications',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const NotificationsScreen())),
                          ),

                          const Divider(color: AppColors.divider, height: 1),

                          _MenuItem(
                            icon: Icons.logout,
                            label: 'LOGOUT',
                            onTap: _showSignOutDialog,
                            isDestructive: true,
                          ),

                          const SizedBox(height: 32),
                          Text(
                            'StyleSphere\n© 2024 · Private Collection',
                            style: AppTextStyles.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildNotLoggedIn(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text('Not Signed In', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 8),
          Text('Please log in to view your profile',
              style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _avatarPlaceholder() => Container(
        color: AppColors.cardBg,
        child: const Icon(Icons.person, color: AppColors.textMuted, size: 36),
      );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isDestructive ? color : AppColors.gold),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label,
                  style: AppTextStyles.bodyLarge.copyWith(color: color)),
            ),
            if (!isDestructive)
              const Icon(Icons.arrow_forward_ios,
                  size: 13, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(value,
            style: AppTextStyles.headlineSmall.copyWith(color: AppColors.gold)),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}
