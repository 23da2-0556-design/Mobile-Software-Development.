import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/buttons.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedSize;
  String _selectedColor = '';
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
    if (widget.product.colors.isNotEmpty) {
      _selectedColor = widget.product.colors.first;
    }
  }

  void _addToCart() {
    if (_selectedSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a size'),
          backgroundColor: AppColors.cardBg,
        ),
      );
      return;
    }
    context.read<CartProvider>().addItem(
          widget.product,
          _selectedSize!,
          _selectedColor,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.product.name} added to cart'),
        backgroundColor: AppColors.cardBg,
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: AppColors.gold,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Product image + back button
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.width,
                pinned: true,
                backgroundColor: AppColors.primaryBg,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBg.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: AppColors.textPrimary, size: 16),
                  ),
                ),
                actions: [
                  Consumer<WishlistProvider>(
                    builder: (context, wishlist, child) {
                      final isFav = wishlist.isFavorite(p);
                      return GestureDetector(
                        onTap: () => wishlist.toggleFavorite(p),
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBg.withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? AppColors.gold : AppColors.textPrimary,
                            size: 18,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: p.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (ctx, url) =>
                        Container(color: AppColors.cardBg),
                    errorWidget: (ctx, url, err) => Container(
                      color: AppColors.cardBg,
                      child: const Icon(Icons.image,
                          color: AppColors.textMuted, size: 60),
                    ),
                  ),
                ),
              ),

              // Product details
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name + price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: AppTextStyles.headlineLarge),
                                const SizedBox(height: 4),
                                Text(p.brand,
                                    style: AppTextStyles.bodyMedium),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('\$${p.price.toStringAsFixed(0)}',
                                  style: AppTextStyles.price),
                              if (p.originalPrice != null)
                                Text(
                                  '\$${p.originalPrice!.toStringAsFixed(0)}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      // Rating
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              i < p.rating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: AppColors.gold,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${p.rating} (${p.reviewCount} reviews)',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      const Divider(color: AppColors.divider),
                      const SizedBox(height: 16),

                      // Description
                      Text('Description',
                          style: AppTextStyles.headlineSmall),
                      const SizedBox(height: 8),
                      Text(p.description,
                          style: AppTextStyles.bodyMedium
                              .copyWith(height: 1.6)),

                      const SizedBox(height: 20),

                      // Color selection
                      if (p.colors.isNotEmpty) ...[
                        Row(
                          children: [
                            Text('Color: ',
                                style: AppTextStyles.headlineSmall),
                            Text(_selectedColor,
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.gold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: p.colors
                              .map((c) => GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedColor = c),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                          milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _selectedColor == c
                                            ? AppColors.gold
                                            : AppColors.cardBg,
                                        borderRadius:
                                            BorderRadius.circular(2),
                                        border: Border.all(
                                          color: _selectedColor == c
                                              ? AppColors.gold
                                              : AppColors.inputBorder,
                                        ),
                                      ),
                                      child: Text(
                                        c,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: _selectedColor == c
                                              ? AppColors.textDark
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Size selection
                      if (p.sizes.isNotEmpty &&
                          p.sizes.first != 'One Size') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Size', style: AppTextStyles.headlineSmall),
                            Text('Size Guide',
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.gold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: p.sizes
                              .map((s) => GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedSize = s),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                          milliseconds: 200),
                                      width: 46,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: _selectedSize == s
                                            ? AppColors.gold
                                            : AppColors.cardBg,
                                        borderRadius:
                                            BorderRadius.circular(4),
                                        border: Border.all(
                                          color: _selectedSize == s
                                              ? AppColors.gold
                                              : AppColors.inputBorder,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          s,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: _selectedSize == s
                                                ? AppColors.textDark
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Quantity
                      Row(
                        children: [
                          Text('Quantity',
                              style: AppTextStyles.headlineSmall),
                          const Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: Row(
                              children: [
                                _QtyBtn(
                                  icon: Icons.remove,
                                  onTap: () {
                                    if (_quantity > 1) {
                                      setState(() => _quantity--);
                                }
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Text(
                                    '$_quantity',
                                    style: AppTextStyles.headlineSmall,
                                  ),
                                ),
                                _QtyBtn(
                                  icon: Icons.add,
                                  onTap: () =>
                                      setState(() => _quantity++),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: AppColors.primaryBg,
                border: Border(
                    top: BorderSide(color: AppColors.divider, width: 0.5)),
              ),
              child: PrimaryButton(
                text: 'ADD TO CART',
                onPressed: _addToCart,
                icon: Icons.shopping_bag_outlined,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }
}
