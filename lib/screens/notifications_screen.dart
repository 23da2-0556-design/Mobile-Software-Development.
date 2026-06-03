import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../widgets/app_bar.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: const StyleSphereAppBar(showBack: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Notifications', style: AppTextStyles.headlineMedium),
                TextButton(
                  onPressed: () {},
                  child: Text('Mark all as read', style: TextStyle(color: AppColors.gold, fontSize: 12)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _SectionHeader(title: 'Today'),
                _NotificationTile(
                  icon: Icons.local_shipping_outlined,
                  title: 'Order Delivered',
                  body: 'Your order #ORD-019022 has been delivered successfully.',
                  time: '2h ago',
                  isUnread: true,
                ),
                _NotificationTile(
                  icon: Icons.sell_outlined,
                  title: 'Flash Sale!',
                  body: 'Get up to 50% off on all accessories. Limited time offer.',
                  time: '5h ago',
                  isUnread: true,
                ),
                const SizedBox(height: 16),
                _SectionHeader(title: 'Yesterday'),
                _NotificationTile(
                  icon: Icons.favorite_border,
                  title: 'Item back in stock',
                  body: 'The Silk Evening Gown from your wishlist is back in stock.',
                  time: '1d ago',
                  isUnread: false,
                ),
                _NotificationTile(
                  icon: Icons.account_circle_outlined,
                  title: 'Security Alert',
                  body: 'Your password was successfully changed.',
                  time: '1d ago',
                  isUnread: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(title, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String time;
  final bool isUnread;

  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.isUnread,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? AppColors.cardBg : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.gold, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: AppTextStyles.headlineSmall.copyWith(fontSize: 14)),
                    Text(time, style: AppTextStyles.bodySmall),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
          if (isUnread)
            Container(
              margin: const EdgeInsets.only(left: 10, top: 4),
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
