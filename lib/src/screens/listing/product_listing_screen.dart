import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/product_service.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../state/app_state.dart';
import '../../widgets/category_pills.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/skeleton.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key, this.categoryQuery});

  final String? categoryQuery;

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  bool _loadingSkeleton = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 550)).then((_) {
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

  ProductCategory? _categoryFromQuery() {
    final q = widget.categoryQuery;
    if (q == null || q.isEmpty) return null;
    for (final c in ProductCategory.values) {
      if (c.name.toLowerCase() == q.toLowerCase()) return c;
    }
    return null;
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 110), () {
      if (!mounted) return;
      context.read<AppState>().setSearchQuery(v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final categoryContext = _categoryFromQuery();

    return StreamBuilder<List<Product>>(
      stream: ProductService().streamProducts(),
      builder: (context, snapshot) {
        final sourceProducts = snapshot.data ?? [];
        final products = app.filteredProducts(
          categoryContext: categoryContext,
          sourceItems: sourceProducts,
        );
        
        final isLoading = _loadingSkeleton || (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData);

        if (_search.text != app.searchQuery) {
          // Keep text field in sync when user searches from Home.
          _search.text = app.searchQuery;
          _search.selection = TextSelection.fromPosition(
            TextPosition(offset: _search.text.length),
          );
        }

        return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          PopupMenuButton<ProductSort>(
            tooltip: 'Sort',
            initialValue: app.sort,
            onSelected: (v) => context.read<AppState>().setSort(v),
            itemBuilder: (context) => ProductSort.values
                .map((s) => PopupMenuItem(value: s, child: Text(s.label)))
                .toList(),
            icon: const Icon(Icons.sort_rounded),
          ),
          IconButton(
            tooltip: 'Clear filters',
            onPressed: app.activeFilters.isEmpty && categoryContext == null
                ? null
                : () => context.read<AppState>().clearFilters(),
            icon: const Icon(Icons.filter_alt_off_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Skeleton(
              enabled: isLoading,
              child: TextField(
                controller: _search,
                onChanged: _onSearch,
                decoration: InputDecoration(
                  hintText: 'Search products by name…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: app.searchQuery.isEmpty
                      ? null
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
          ),
          SizedBox(
            height: 54,
            child: CategoryPills(
              categories: ProductCategory.values,
              selected: {
                ...app.activeFilters,
                if (categoryContext != null) categoryContext,
              },
              onToggle: (c) {
                if (categoryContext == c) {
                  context.go('/listing');
                  return;
                }
                context.read<AppState>().toggleFilter(c);
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  '${products.length} items',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface.withOpacity(0.78),
                  ),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => _showFiltersSheet(context, categoryContext),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text(
                    'Filter',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: products.isEmpty
                ? EmptyState(
                    title: 'No results',
                    subtitle:
                        'Try a different keyword or clear filters to find your vibe.',
                    icon: Icons.search_off_rounded,
                    actionLabel: 'Clear search & filters',
                    onAction: () {
                      _search.clear();
                      context.read<AppState>()
                        ..setSearchQuery('')
                        ..clearFilters();
                      context.go('/listing');
                    },
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, i) {
                      final Product p = products[i];
                      return Skeleton(
                        enabled: isLoading,
                        child: ProductCard(
                          product: p,
                          isWished: app.isWished(p.id),
                          onToggleWish: () =>
                              context.read<AppState>().toggleWishlist(p.id),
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

  Future<void> _showFiltersSheet(
    BuildContext context,
    ProductCategory? categoryContext,
  ) async {
    final app = context.read<AppState>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        final selected = <ProductCategory>{
          ...app.activeFilters,
          if (categoryContext != null) categoryContext,
        };
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            20 + MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filters',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              CategoryPills(
                categories: ProductCategory.values,
                selected: selected,
                scrollable: false,
                onToggle: (c) => app.toggleFilter(c),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        app.clearFilters();
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Clear',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Apply',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

