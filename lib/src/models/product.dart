import 'package:cloud_firestore/cloud_firestore.dart';
import 'product_category.dart';

class Product {
  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.rating,
    required this.images,
    required this.categories,
    required this.sizes,
    this.isFeatured = false,
    this.isTrending = false,
    this.accentSeed = 0,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    // Parse category string to enum safely
    final categoryStr = data['category'] as String? ?? '';
    ProductCategory? parsedCategory;
    for (final c in ProductCategory.values) {
      if (c.label.toLowerCase() == categoryStr.toLowerCase() || c.name.toLowerCase() == categoryStr.toLowerCase()) {
        parsedCategory = c;
        break;
      }
    }

    return Product(
      id: doc.id,
      name: data['name'] ?? 'Unknown Product',
      brand: 'Vestra', // Default brand
      price: (data['price'] ?? 0).toDouble(),
      rating: 4.5, // Default rating
      images: [data['image'] ?? 'https://via.placeholder.com/400'],
      categories: {
        if (parsedCategory != null) parsedCategory else ProductCategory.streetwear
      },
      sizes: ['S', 'M', 'L'], // Default sizes
      isFeatured: true, // Show on home screen by default
      isTrending: true,
      accentSeed: doc.id.hashCode % 10,
    );
  }

  final String id;
  final String name;
  final String brand;
  final double price;
  final double rating;
  final List<String> images;
  final Set<ProductCategory> categories;
  final List<String> sizes;
  final bool isFeatured;
  final bool isTrending;

  /// Used to generate colorful gradients deterministically.
  final int accentSeed;
}

