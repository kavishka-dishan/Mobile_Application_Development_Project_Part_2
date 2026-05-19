import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/order_service.dart';
import '../data/product_service.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_model.dart';
import '../models/product.dart';
import '../models/product_category.dart';

class AppState extends ChangeNotifier {
  bool _bootstrapped = false;
  bool _loggedIn = false;
  bool _splashDone = false;

  ThemeMode _themeMode = ThemeMode.dark;

  final List<Product> _products = [];
  final Map<String, int> _cartQtyByProductId = {};
  final Set<String> _wishlist = {};
  final List<Order> _orders = [];
  final List<OrderModel> _orderHistory = [];

  String _searchQuery = '';
  final Set<ProductCategory> _activeFilters = {};
  ProductSort _sort = ProductSort.featured;

  String _profileName = '';
  String _profileEmail = '';
  String _profilePhone = '';

  bool get isBootstrapped => _bootstrapped;
  bool get isLoggedIn => _loggedIn;
  bool get isSplashDone => _splashDone;
  ThemeMode get themeMode => _themeMode;

  List<Product> get allProducts => List.unmodifiable(_products);

  String get searchQuery => _searchQuery;
  Set<ProductCategory> get activeFilters => Set.unmodifiable(_activeFilters);
  ProductSort get sort => _sort;

  Set<String> get wishlist => Set.unmodifiable(_wishlist);
  List<Order> get orders => List.unmodifiable(_orders);
  List<OrderModel> get orderHistory => List.unmodifiable(_orderHistory);

  String get profileDisplayName => _profileName;
  String get profileEmail => _profileEmail;
  String get profilePhone => _profilePhone;

  List<CartItem> get cartItems {
    final items = <CartItem>[];
    for (final entry in _cartQtyByProductId.entries) {
      final product = productById(entry.key);
      if (product == null) continue;
      items.add(CartItem(product: product, quantity: entry.value));
    }
    items.sort((a, b) => b.product.price.compareTo(a.product.price));
    return items;
  }

  double get cartTotal =>
      cartItems.fold(0, (sum, item) => sum + item.lineTotal);

  int get cartCount =>
      _cartQtyByProductId.values.fold(0, (sum, qty) => sum + qty);

  Future<void> bootstrap() async {
    _startSplashTimer();
    ProductService().streamProducts().listen((products) {
      _products
        ..clear()
        ..addAll(products);
      notifyListeners();
    });

    FirebaseAuth.instance.authStateChanges().listen((user) {
      _loggedIn = user != null;
      if (user != null) {
        _profileEmail = user.email ?? '';
        _profileName = user.displayName ?? '';
        _profilePhone = user.phoneNumber ?? '';
      } else {
        _profileEmail = '';
        _profileName = '';
        _profilePhone = '';
      }
      notifyListeners();
    });
    
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _bootstrapped = true;
    notifyListeners();
  }

  void _startSplashTimer() {
    if (_splashDone) return;
    Timer(const Duration(milliseconds: 2300), () {
      _splashDone = true;
      notifyListeners();
    });
  }

  void login({required String email, required String password}) {
    _loggedIn = true;
    final e = email.trim();
    if (e.isNotEmpty) {
      _profileEmail = e;
    }
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && name.trim().isNotEmpty) {
      await user.updateDisplayName(name.trim());
    }
    
    _profileName = name.trim().isEmpty ? _profileName : name.trim();
    _profileEmail = email.trim().isEmpty ? _profileEmail : email.trim();
    _profilePhone = phone.trim();
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    _loggedIn = false;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  Product? productById(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  void setSearchQuery(String value) {
    _searchQuery = value.trim();
    notifyListeners();
  }

  void toggleFilter(ProductCategory c) {
    if (_activeFilters.contains(c)) {
      _activeFilters.remove(c);
    } else {
      _activeFilters.add(c);
    }
    notifyListeners();
  }

  void clearFilters() {
    _activeFilters.clear();
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    _sort = sort;
    notifyListeners();
  }

  List<Product> filteredProducts({ProductCategory? categoryContext, List<Product>? sourceItems}) {
    Iterable<Product> items = sourceItems ?? _products;

    final q = _searchQuery.toLowerCase();
    if (q.isNotEmpty) {
      items = items.where((p) => p.name.toLowerCase().contains(q));
    }

    final filters = <ProductCategory>{..._activeFilters};
    if (categoryContext != null) filters.add(categoryContext);
    if (filters.isNotEmpty) {
      items = items.where((p) => p.categories.any(filters.contains));
    }

    final list = items.toList();
    switch (_sort) {
      case ProductSort.featured:
        list.sort((a, b) => (b.isFeatured ? 1 : 0) - (a.isFeatured ? 1 : 0));
        break;
      case ProductSort.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSort.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSort.ratingHighToLow:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return list;
  }

  bool isWished(String productId) => _wishlist.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlist.contains(productId)) {
      _wishlist.remove(productId);
    } else {
      _wishlist.add(productId);
    }
    notifyListeners();
  }

  int quantityInCart(String productId) => _cartQtyByProductId[productId] ?? 0;

  void addToCart(String productId, {int qty = 1}) {
    _cartQtyByProductId[productId] = quantityInCart(productId) + qty;
    notifyListeners();
  }

  void setCartQty(String productId, int qty) {
    if (qty <= 0) {
      _cartQtyByProductId.remove(productId);
    } else {
      _cartQtyByProductId[productId] = qty;
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cartQtyByProductId.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _cartQtyByProductId.clear();
    notifyListeners();
  }

  Future<void> placeOrder({
    required String addressLine,
    required String paymentLabel,
    required String customerName,
    required String customerPhone,
  }) async {
    final items = cartItems;
    if (items.isEmpty) return;

    final now = DateTime.now();
    for (final item in items) {
      _orderHistory.insert(
        0,
        OrderModel(
          id: 'oi${DateTime.now().microsecondsSinceEpoch}',
          productName: item.product.name,
          image: item.product.images.first,
          price: item.product.price,
          quantity: item.quantity,
          totalPrice: item.lineTotal,
          date: now,
        ),
      );
    }

    final order = Order(
      id: 'o${DateTime.now().millisecondsSinceEpoch}',
      placedAt: DateTime.now(),
      items: items,
      total: cartTotal,
      paymentLabel: paymentLabel,
      addressLine: addressLine,
      customerName: customerName,
      customerPhone: customerPhone,
    );

    try {
      await OrderService().placeOrder(order);
      _orders.insert(0, order);
      clearCart();
      notifyListeners();
    } catch (e) {
      // Handle error if needed
      print("Failed to place order: $e");
      rethrow;
    }
  }
}

