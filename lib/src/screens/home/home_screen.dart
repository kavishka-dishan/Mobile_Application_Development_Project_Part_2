import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/product_service.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../state/app_state.dart';
import '../../widgets/category_pills.dart';
import '../../widgets/product_card.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/vestra_gradients.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  bool _loadingSkeleton = true;

  @override
  void initState() {
    super.initState();
    // Fake initial loading placeholders to show skeleton UI.
    Future<void>.delayed(const Duration(milliseconds: 650)).then((_) {
      if (!mounted) return;
      setState(() => _loadingSkeleton = false);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      context.read<AppState>().setSearchQuery(v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<Product>>(
      stream: ProductService().streamProducts(),
      builder: (context, snapshot) {
        final products = snapshot.data ?? [];
        final featured = products.where((p) => p.isFeatured).toList();
        final isSearching = app.searchQuery.isNotEmpty;
        final trending = app.filteredProducts(sourceItems: products).where((p) => p.isTrending).toList();
        final gridItems = isSearching 
            ? app.filteredProducts(sourceItems: products) 
            : (trending.isEmpty ? products : trending);
        
        final isLoading = _loadingSkeleton || (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Vestra'),
            actions: [
              IconButton(
                tooltip: 'Theme',
                onPressed: () => context.read<AppState>().toggleTheme(),
                icon: const Icon(Icons.dark_mode_rounded),
              ),
              IconButton(
                tooltip: 'Wishlist',
                onPressed: () {
                  context.go('/?tab=home');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Wishlist lives on product cards (tap the heart).')),
                  );
                },
                icon: const Icon(Icons.favorite_border_rounded),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(
                    enabled: isLoading,
                    child: TextField(
                      controller: _search,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: 'Search sneakers, hoodies, slides…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: app.searchQuery.isEmpty
                            ? IconButton(
                                onPressed: () => context.go('/listing'),
                                icon: const Icon(Icons.tune_rounded),
                              )
                            : IconButton(
                                onPressed: () {
                                  _search.clear();
                                  context.read<AppState>().setSearchQuery('');
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text(
                        'Categories',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.go('/listing'),
                        child: const Text(
                          'See all',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Skeleton(
              enabled: isLoading,
              child: SizedBox(
                height: 54,
                child: CategoryPills(
                  categories: ProductCategory.values,
                  selected: app.activeFilters,
                  onToggle: (c) {
                    context.read<AppState>().toggleFilter(c);
                    context.go('/listing?category=${Uri.encodeComponent(c.name)}');
                  },
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Row(
                children: [
                  const Text(
                    'Featured',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    'Fresh drops',
                    style: TextStyle(
                      color: scheme.onSurface.withOpacity(0.7),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Skeleton(
              enabled: isLoading,
              child: CarouselSlider(
                options: CarouselOptions(
                  height: 210,
                  viewportFraction: 0.86,
                  enlargeCenterPage: true,
                  enableInfiniteScroll: featured.length > 1,
                  autoPlay: featured.length > 1,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayCurve: Curves.easeOutCubic,
                ),
                items: (featured.isEmpty ? _fallbackFeatured() : featured)
                    .map((p) => _FeaturedCard(product: p))
                    .toList(),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Row(
                children: [
                  Text(
                    isSearching ? 'Search Results' : 'Trending',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => context.go('/listing'),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text(
                      'Shop',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: SliverGrid.builder(
              itemCount: gridItems.take(6).length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (context, i) {
                final list = gridItems.take(6).toList();
                final p = list[i];
                return Skeleton(
                  enabled: isLoading,
                  child: ProductCard(
                    product: p,
                    isWished: app.isWished(p.id),
                    onToggleWish: () => context.read<AppState>().toggleWishlist(p.id),
                    onTap: () => context.push('/product/${p.id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
      },
    );
  }

  List<Product> _fallbackFeatured() {
    return [
      Product(
        id: 'fallback',
        name: 'Featured Drop',
        brand: 'Vestra',
        price: 0,
        rating: 5,
        images: const ['https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1200&q=80'],
        categories: {ProductCategory.streetwear},
        sizes: const ['M'],
        isFeatured: true,
      ),
    ];
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: () => context.push('/product/${product.id}'),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: isDark
              ? VestraGradients.neon(product.accentSeed)
              : VestraGradients.pastel(product.accentSeed),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.50 : 0.10),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  product.images.first,
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(isDark ? 0.18 : 0.06),
                  colorBlendMode: BlendMode.darken,
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: FrostedGlass(
                  radius: 22,
                  opacity: isDark ? 0.18 : 0.24,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                product.brand,
                                style: TextStyle(
                                  color: scheme.onSurface.withOpacity(0.75),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => context.push('/product/${product.id}'),
                          child: const Text(
                            'Shop',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

