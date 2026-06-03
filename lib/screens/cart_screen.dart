import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../providers/cart_provider.dart';
import '../widgets/app_bar.dart';
import '../widgets/buttons.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: StyleSphereAppBar(
        showBack: Navigator.canPop(context),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => cart.clear(),
              child: Text('Clear All',
                  style:
                      AppTextStyles.bodySmall.copyWith(color: AppColors.gold)),
            ),
        ],
      ),
      body: cart.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.gold))
          : cart.items.isEmpty
          ? _EmptyCart()
          : Column(
              children: [
                // Title
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      Text('Your Bag', style: AppTextStyles.headlineLarge),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Items list
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.divider, height: 1),
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            // Product image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: CachedNetworkImage(
                                imageUrl: item.product.imageUrl,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                placeholder: (_, _) => Container(
                                    color: AppColors.cardBg),
                                errorWidget: (_, _, _) => Container(
                                  color: AppColors.cardBg,
                                  child: const Icon(Icons.image,
                                      color: AppColors.textMuted),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.product.name,
                                          style: AppTextStyles.headlineSmall
                                              .copyWith(fontSize: 14),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            cart.removeItem(i),
                                        child: const Icon(Icons.close,
                                            size: 16,
                                            color: AppColors.textMuted),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.product.brand} · ${item.selectedColor} / ${item.selectedSize}',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        '\$${item.product.price.toStringAsFixed(0)}',
                                        style: AppTextStyles.priceSmall,
                                      ),
                                      const Spacer(),
                                      // Quantity control
                                      Container(
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: AppColors.cardBg,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: AppColors.inputBorder),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _SmallQtyBtn(
                                              icon: Icons.remove,
                                              onTap: () =>
                                                  cart.decrementQuantity(i),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            _SmallQtyBtn(
                                              icon: Icons.add,
                                              onTap: () =>
                                                  cart.incrementQuantity(i),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Order summary + checkout
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  decoration: const BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _SummaryRow('Shipping', '\$${cart.shippingFee.toStringAsFixed(2)}'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: AppColors.divider),
                      ),
                      _SummaryRow(
                        'Total',
                        '\$${cart.total.toStringAsFixed(2)}',
                        isTotal: true,
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        text: 'CHECKOUT',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CheckoutScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  const _SummaryRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.headlineSmall
              : AppTextStyles.bodyMedium,
        ),
        Text(
          value,
          style: isTotal
              ? AppTextStyles.price
              : AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _SmallQtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SmallQtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Icon(icon, size: 12, color: AppColors.textPrimary),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text('Your bag is empty',
              style: AppTextStyles.headlineMedium),
          const SizedBox(height: 8),
          Text('Add items to get started',
              style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
