import 'package:flutter/material.dart';

import '../models/product_category.dart';

class CategoryPills extends StatelessWidget {
  const CategoryPills({
    super.key,
    required this.categories,
    required this.selected,
    required this.onToggle,
    this.scrollable = true,
  });

  final List<ProductCategory> categories;
  final Set<ProductCategory> selected;
  final ValueChanged<ProductCategory> onToggle;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final children = categories
        .map(
          (c) => Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilterChip(
              label: Text(
                c.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              selected: selected.contains(c),
              onSelected: (_) => onToggle(c),
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
          ),
        )
        .toList();

    if (!scrollable) {
      return Wrap(runSpacing: 10, spacing: 10, children: children);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20, right: 10),
      child: Row(children: children),
    );
  }
}

