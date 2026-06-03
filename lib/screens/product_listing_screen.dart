import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../data/sample_products.dart';
import '../models/product.dart';
import '../widgets/app_bar.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ProductListingScreen extends StatefulWidget {
  final String? initialCategory;
  const ProductListingScreen({super.key, this.initialCategory});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

enum SortOption { recommended, newest, priceLowHigh, priceHighLow }

class _ProductListingScreenState extends State<ProductListingScreen> {
  late String _selectedCategory;
  SortOption _sortOption = SortOption.recommended;
  final List<String> _categories = ['All', 'Dress', 'Shoes', 'Bags', 'Accessories'];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'All';
  }

  List<Product> get _products {
    var list = getProductsByCategory(_selectedCategory).toList();
    switch (_sortOption) {
      case SortOption.priceLowHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.newest:
        list = list.reversed.toList();
        break;
      case SortOption.recommended:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: StyleSphereAppBar(
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.textPrimary, size: 20),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = _categories[i];
                  final isActive = cat == _selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.gold : AppColors.cardBg,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: isActive
                              ? AppColors.gold
                              : AppColors.inputBorder,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: isActive
                              ? AppColors.textDark
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Results count
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Text(
                  '${_products.length} items',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),

          // Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _products.length,
              itemBuilder: (context, i) {
                return ProductCard(
                  product: _products[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailScreen(product: _products[i]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24, 
                  24, 
                  24, 
                  32 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Filter & Sort', style: AppTextStyles.headlineMedium),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Sort By', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: 12),
                  _buildSortOption('Recommended', SortOption.recommended, setModalState),
                  _buildSortOption('Newest Arrivals', SortOption.newest, setModalState),
                  _buildSortOption('Price: Low to High', SortOption.priceLowHigh, setModalState),
                  _buildSortOption('Price: High to Low', SortOption.priceHighLow, setModalState),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text('APPLY', style: AppTextStyles.button.copyWith(color: AppColors.textDark)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  Widget _buildSortOption(String label, SortOption value, StateSetter setModalState) {
    final isSelected = _sortOption == value;
    return InkWell(
      onTap: () {
        setModalState(() => _sortOption = value);
        setState(() {});
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? AppColors.gold : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (isSelected) const Icon(Icons.check, color: AppColors.gold, size: 20),
          ],
        ),
      ),
    );
  }
}
