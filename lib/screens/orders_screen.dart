import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../widgets/app_bar.dart';

class OrdersScreen extends StatefulWidget {
  final bool showSuccess;
  const OrdersScreen({super.key, this.showSuccess = false});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.showSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSuccessDialog();
      });
    }
  }

  void _showSuccessDialog() {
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
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check,
                    color: AppColors.textDark, size: 30),
              ),
              const SizedBox(height: 16),
              Text('Order Placed!', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Your order has been confirmed and will be delivered soon.',
                style: AppTextStyles.bodyMedium.copyWith(height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                  ),
                  child:
                      Text('VIEW ORDERS', style: AppTextStyles.button),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.processing:
        return AppColors.gold;
      case OrderStatus.inTransit:
        return Colors.blueAccent;
      case OrderStatus.returned:
        return AppColors.error;
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().userId;

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: const StyleSphereAppBar(showBack: true),
      body: Column(
        children: [
          // Title + tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: AppColors.gold, size: 14),
                  ),
                ),
                Text('Orders History',
                    style: AppTextStyles.headlineMedium),
                const Spacer(),
                _TabBtn(
                    label: 'Shopping',
                    isActive: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0)),
                const SizedBox(width: 8),
                _TabBtn(
                    label: 'All Total',
                    isActive: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: userId == null
                ? _buildNotLoggedIn()
                : StreamBuilder<List<Order>>(
                    stream:
                        DatabaseService().getOrders(userId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.gold),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Error loading orders',
                              style: AppTextStyles.bodyMedium),
                        );
                      }

                      final orders = snapshot.data ?? [];

                      // "All Total" tab shows a summary card
                      if (_tabIndex == 1) {
                        return _buildTotalSummary(orders);
                      }

                      if (orders.isEmpty) {
                        return _buildEmptyOrders();
                      }

                      return ListView.separated(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: orders.length,
                        separatorBuilder: (context, index) => const Divider(
                            color: AppColors.divider, height: 1),
                        itemBuilder: (_, i) {
                          final order = orders[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBg,
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: AppColors.gold,
                                      size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(order.id,
                                          style: AppTextStyles
                                              .headlineSmall
                                              .copyWith(fontSize: 13)),
                                      const SizedBox(height: 3),
                                      Text(
                                        _formatDate(order.date),
                                        style: AppTextStyles.bodySmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets
                                            .symmetric(
                                            horizontal: 8,
                                            vertical: 2),
                                        decoration: BoxDecoration(
                                          color: _statusColor(
                                                  order.status)
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _statusColor(
                                                    order.status)
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Text(
                                          '● ${order.statusText}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: _statusColor(
                                                order.status),
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '\$${order.total.toStringAsFixed(0)}',
                                  style: AppTextStyles.priceSmall,
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyOrders() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text('No orders yet', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 8),
          Text('Your placed orders will appear here',
              style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildNotLoggedIn() {
    return Center(
      child: Text('Please log in to view orders',
          style: AppTextStyles.bodyMedium),
    );
  }

  Widget _buildTotalSummary(List<Order> orders) {
    final totalSpent =
        orders.fold<double>(0, (sum, o) => sum + o.total);
    final delivered =
        orders.where((o) => o.status == OrderStatus.delivered).length;
    final processing =
        orders.where((o) => o.status == OrderStatus.processing).length;
    final inTransit =
        orders.where((o) => o.status == OrderStatus.inTransit).length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummaryCard(
            label: 'Total Spent',
            value: '\$${totalSpent.toStringAsFixed(2)}',
            icon: Icons.payments_outlined,
            color: AppColors.gold,
          ),
          const SizedBox(height: 12),
          _SummaryCard(
            label: 'Total Orders',
            value: '${orders.length}',
            icon: Icons.shopping_bag_outlined,
            color: AppColors.gold,
          ),
          const SizedBox(height: 12),
          _SummaryCard(
            label: 'Delivered',
            value: '$delivered',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
          ),
          const SizedBox(height: 12),
          _SummaryCard(
            label: 'Processing',
            value: '$processing',
            icon: Icons.hourglass_top_outlined,
            color: AppColors.gold,
          ),
          const SizedBox(height: 12),
          _SummaryCard(
            label: 'In Transit',
            value: '$inTransit',
            icon: Icons.local_shipping_outlined,
            color: Colors.blueAccent,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 14),
          Text(label, style: AppTextStyles.bodyMedium),
          const Spacer(),
          Text(value,
              style: AppTextStyles.headlineSmall
                  .copyWith(color: color, fontSize: 15)),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _TabBtn(
      {required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.gold : AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color:
                isActive ? AppColors.textDark : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
