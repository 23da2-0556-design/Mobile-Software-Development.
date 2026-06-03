import '../models/product.dart';

final List<Product> sampleProducts = [
  Product(
    id: '1',
    name: 'Luna Bag',
    brand: 'StyleSphere',
    price: 145.00,
    originalPrice: 200.00,
    imageUrl:
        'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=400&q=80',
    category: 'Bags',
    description:
        'A luxurious leather tote with gold hardware accents. Perfect for the modern woman who values both style and functionality.',
    sizes: ['One Size'],
    colors: ['Brown', 'Black', 'Camel'],
    rating: 4.8,
    reviewCount: 124,
  ),
  Product(
    id: '2',
    name: 'Arc Earrings',
    brand: 'StyleSphere',
    price: 105.00,
    imageUrl:
        'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?w=400&q=80',
    category: 'Accessories',
    description:
        'Minimalist gold arc earrings crafted from 18k gold-plated brass. Lightweight and elegant for everyday wear.',
    sizes: ['One Size'],
    colors: ['Gold', 'Silver'],
    rating: 4.6,
    reviewCount: 87,
  ),
  Product(
    id: '3',
    name: 'Silk Scarf',
    brand: 'StyleSphere',
    price: 120.00,
    imageUrl:
        'https://images.unsplash.com/photo-1601924994987-69e26d50dc26?w=400&q=80',
    category: 'Accessories',
    description:
        'Pure silk scarf with hand-rolled edges. Features an exclusive botanical print inspired by the gardens of Versailles.',
    sizes: ['One Size'],
    colors: ['Ivory', 'Navy', 'Sage'],
    rating: 4.9,
    reviewCount: 203,
  ),
  Product(
    id: '4',
    name: 'Sculptural Heel',
    brand: 'StyleSphere',
    price: 840.00,
    imageUrl:
        'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=400&q=80',
    category: 'Shoes',
    description:
        'Architectural sculptural heels that make a bold statement. Hand-crafted in Italy from premium leather.',
    sizes: ['36', '37', '38', '39', '40', '41'],
    colors: ['Nude', 'Black', 'White'],
    rating: 4.7,
    reviewCount: 56,
  ),
  Product(
    id: '5',
    name: 'Structured Wool Coat',
    brand: 'StyleSphere',
    price: 420.00,
    originalPrice: 580.00,
    imageUrl:
        'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=400&q=80',
    category: 'Dress',
    description:
        'A timeless structured coat crafted from premium Italian wool. Features clean lines and a tailored silhouette.',
    sizes: ['XS', 'S', 'M', 'L', 'XL'],
    colors: ['Camel', 'Charcoal', 'Ivory'],
    rating: 4.9,
    reviewCount: 178,
  ),
  Product(
    id: '6',
    name: 'Silk Wrap Dress',
    brand: 'StyleSphere',
    price: 285.00,
    imageUrl:
        'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
    category: 'Dress',
    description:
        'Flowing silk wrap dress with a flattering silhouette. Perfect for both day and evening wear.',
    sizes: ['XS', 'S', 'M', 'L'],
    colors: ['Dusty Rose', 'Sage', 'Midnight Blue'],
    rating: 4.6,
    reviewCount: 92,
  ),
  Product(
    id: '7',
    name: 'Leather Ankle Boots',
    brand: 'StyleSphere',
    price: 395.00,
    imageUrl:
        'https://images.unsplash.com/photo-1544441893-675973e31985?w=400&q=80',
    category: 'Shoes',
    description:
        'Classic leather ankle boots with a block heel. Versatile enough for both casual and formal occasions.',
    sizes: ['36', '37', '38', '39', '40', '41'],
    colors: ['Black', 'Cognac'],
    rating: 4.8,
    reviewCount: 145,
  ),
  Product(
    id: '8',
    name: 'Chain Shoulder Bag',
    brand: 'StyleSphere',
    price: 320.00,
    imageUrl:
        'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=400&q=80',
    category: 'Bags',
    description:
        'Compact quilted shoulder bag with gold chain strap. A modern take on a classic silhouette.',
    sizes: ['One Size'],
    colors: ['Black', 'Beige', 'Burgundy'],
    rating: 4.7,
    reviewCount: 113,
  ),
];

List<Product> getProductsByCategory(String category) {
  if (category == 'All') return sampleProducts;
  return sampleProducts
      .where((p) => p.category == category)
      .toList();
}
