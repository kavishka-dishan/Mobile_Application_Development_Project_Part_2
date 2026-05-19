import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/vestra_gradients.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _index = 0;
  String? _size;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final Product? p = app.productById(widget.productId);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          title: 'Product not found',
          subtitle: 'This item may no longer be available.',
          icon: Icons.error_outline_rounded,
          actionLabel: 'Go back',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    _size ??= p.sizes.firstOrNull;

    final gradient = isDark ? VestraGradients.neon(p.accentSeed) : VestraGradients.pastel(p.accentSeed);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(isDark ? 0.70 : 0.08),
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 360,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Wishlist',
                    onPressed: () => context.read<AppState>().toggleWishlist(p.id),
                    icon: Icon(app.isWished(p.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded),
                    color: app.isWished(p.id) ? scheme.secondary : scheme.onSurface,
                  ),
                  const SizedBox(width: 6),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 90, 14, 14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CarouselSlider(
                              options: CarouselOptions(
                                viewportFraction: 1,
                                height: double.infinity,
                                enableInfiniteScroll: p.images.length > 1,
                                onPageChanged: (i, _) => setState(() => _index = i),
                              ),
                              items: p.images.map((url) {
                                return Hero(
                                  tag: 'product_${p.id}',
                                  child: Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, _, __) => Center(
                                      child: Icon(Icons.image_not_supported, color: scheme.onSurface.withOpacity(0.7)),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 12,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(p.images.length, (i) {
                                final selected = i == _index;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  height: 7,
                                  width: selected ? 22 : 7,
                                  decoration: BoxDecoration(
                                    color: scheme.onSurface.withOpacity(selected ? 0.90 : 0.45),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.background,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.brand.toUpperCase(),
                                    style: TextStyle(
                                      letterSpacing: 1.4,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      color: scheme.onSurface.withOpacity(0.65),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${p.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star_rounded, size: 18, color: scheme.tertiary),
                                    const SizedBox(width: 2),
                                    Text(
                                      p.rating.toStringAsFixed(1),
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Select size',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: p.sizes.map((s) {
                            final selected = _size == s;
                            return ChoiceChip(
                              label: Text(s, style: const TextStyle(fontWeight: FontWeight.w800)),
                              selected: selected,
                              onSelected: (_) => setState(() => _size = s),
                              selectedColor: scheme.primary.withOpacity(isDark ? 0.22 : 0.16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: selected
                                      ? scheme.primary.withOpacity(0.35)
                                      : scheme.onSurface.withOpacity(0.10),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        FrostedGlass(
                          radius: 22,
                          opacity: isDark ? 0.10 : 0.18,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Icon(Icons.local_shipping_outlined, color: scheme.onSurface.withOpacity(0.8)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Free delivery over \$99 • Easy returns • Secure checkout',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurface.withOpacity(0.78),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: SafeArea(
              top: false,
              child: FrostedGlass(
                radius: 22,
                opacity: isDark ? 0.16 : 0.22,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        onPressed: () => context.read<AppState>().toggleWishlist(p.id),
                        child: Icon(
                          app.isWished(p.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: app.isWished(p.id) ? scheme.secondary : scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Add to Cart',
                          icon: Icons.shopping_bag_rounded,
                          onPressed: () {
                            context.read<AppState>().addToCart(p.id, qty: 1);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Added to cart'),
                                duration: Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

