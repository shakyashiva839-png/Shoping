import 'package:ecommerce/cart_model.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/order_list.dart';
import 'package:ecommerce/order_model.dart';
import 'package:flutter/material.dart';

enum ProductSort { popular, priceLowToHigh, priceHighToLow, highestRated }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
  });
}

class AppState extends ChangeNotifier {
  AppState._internal();
  static final AppState instance = AppState._internal();

  // Auth & Profile
  bool _isLoggedIn = false;
  String _userName = "Shopper";
  String _userEmail = "shopper@eshop.com";
  String _userPhone = "+91 98765 43210";
  String _userAddress = "221B MG Road, Indiranagar, Bengaluru 560038";
  bool _notificationsEnabled = true;

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  String get userAddress => _userAddress;
  bool get notificationsEnabled => _notificationsEnabled;

  void login({required String email, String? name}) {
    _userEmail = email.trim();
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    } else {
      final prefix = _userEmail.split('@').first;
      _userName = prefix.isNotEmpty
          ? '${prefix[0].toUpperCase()}${prefix.substring(1)}'
          : 'Shopper';
    }
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) {
    _userName = name.trim();
    _userEmail = email.trim();
    _userPhone = phone.trim();
    _userAddress = address.trim();
    notifyListeners();
  }

  void toggleNotifications(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  // Categories
  final List<CategoryModel> categories = const [
    CategoryModel(
      id: 'all',
      title: 'All',
      icon: 'bag.png',
      colorValue: 0xFFFF9800,
    ),
    CategoryModel(
      id: 'beauty',
      title: 'Beauty',
      icon: 'skin-care.png',
      colorValue: 0xFFE91E63,
    ),
    CategoryModel(
      id: 'mobile',
      title: 'Mobile',
      icon: 'responsive.png',
      colorValue: 0xFF2196F3,
    ),
    CategoryModel(
      id: 'health',
      title: 'Health',
      icon: 'medicine.png',
      colorValue: 0xFF4CAF50,
    ),
    CategoryModel(
      id: 'kitchen',
      title: 'Kitchen',
      icon: 'cutlery.png',
      colorValue: 0xFFFF5722,
    ),
    CategoryModel(
      id: 'family',
      title: 'Family',
      icon: 'mother.png',
      colorValue: 0xFF9C27B0,
    ),
  ];

  // Catalog
  final List<Product> _products = const [
    Product(
      id: 'p1',
      title: 'Smart Watch Pro',
      image: 'images1.jpg',
      gallery: ['images1.jpg', 'images2.jpg', 'images3.jpg'],
      price: 2499,
      originalPrice: 4999,
      category: 'Mobile',
      rating: 4.7,
      reviewCount: 342,
      isFlashSale: true,
      description:
          'AMOLED display smartwatch with heart-rate tracking, SpO2 monitor, 7-day battery life, and IP68 water resistance.',
    ),
    Product(
      id: 'p2',
      title: 'Wireless Headphones',
      image: 'images2.jpg',
      gallery: ['images2.jpg', 'images1.jpg', 'images5.jpg'],
      price: 1799,
      originalPrice: 2999,
      category: 'Mobile',
      rating: 4.5,
      reviewCount: 218,
      isFlashSale: true,
      description:
          'Active noise cancellation over-ear headphones with 40 hours of playback, deep bass, and fast USB-C charging.',
    ),
    Product(
      id: 'p3',
      title: '5G Smartphone X',
      image: 'images3.jpg',
      gallery: ['images3.jpg', 'images1.jpg', 'images6.jpg'],
      price: 15999,
      originalPrice: 19999,
      category: 'Mobile',
      rating: 4.8,
      reviewCount: 890,
      isFlashSale: false,
      isNewArrival: true,
      description:
          '6.7-inch 120Hz OLED display, 108MP triple camera, 5000mAh battery with 67W turbo charging.',
    ),
    Product(
      id: 'p4',
      title: 'Running Sneakers',
      image: 'images4.jpg',
      gallery: ['images4.jpg', 'images8.jpg'],
      price: 1499,
      originalPrice: 2499,
      category: 'Family',
      rating: 4.4,
      reviewCount: 164,
      isFlashSale: true,
      isNewArrival: true,
      description:
          'Lightweight breathable mesh running shoes with cushioned EVA sole for all-day comfort.',
    ),
    Product(
      id: 'p5',
      title: 'Mirrorless Camera',
      image: 'images5.jpg',
      gallery: ['images5.jpg', 'images6.jpg'],
      price: 28999,
      originalPrice: 34999,
      category: 'Mobile',
      rating: 4.9,
      reviewCount: 95,
      isFlashSale: false,
      description:
          '24.2MP APS-C sensor with 4K UHD video recording, fast hybrid autofocus, and Wi-Fi sharing.',
    ),
    Product(
      id: 'p6',
      title: 'Ultrabook Laptop 14"',
      image: 'images6.jpg',
      gallery: ['images6.jpg', 'images3.jpg'],
      price: 49999,
      originalPrice: 59999,
      category: 'Mobile',
      rating: 4.7,
      reviewCount: 140,
      isFlashSale: false,
      isNewArrival: true,
      description:
          'Slim aluminum chassis, 16GB RAM, 512GB NVMe SSD, backlit keyboard, and 12-hour battery.',
    ),
    Product(
      id: 'p7',
      title: 'Glow Skincare Kit',
      image: 'images7.jpg',
      gallery: ['images7.jpg', 'images9.jpg'],
      price: 899,
      originalPrice: 1499,
      category: 'Beauty',
      rating: 4.6,
      reviewCount: 412,
      isFlashSale: true,
      isNewArrival: true,
      description:
          'Vitamin C serum, hyaluronic acid moisturizer, and gentle cleanser for daily radiant skin.',
    ),
    Product(
      id: 'p8',
      title: 'Chef Cookware Set',
      image: 'images8.jpg',
      gallery: ['images8.jpg', 'images.jpg'],
      price: 2199,
      originalPrice: 3499,
      category: 'Kitchen',
      rating: 4.5,
      reviewCount: 203,
      isFlashSale: true,
      description:
          'Non-stick granite-coated 5-piece cookware set compatible with induction and gas stoves.',
    ),
    Product(
      id: 'p9',
      title: 'Daily Wellness Pack',
      image: 'images9.jpg',
      gallery: ['images9.jpg', 'images7.jpg'],
      price: 699,
      originalPrice: 999,
      category: 'Health',
      rating: 4.6,
      reviewCount: 178,
      isFlashSale: true,
      description:
          'Complete multivitamin, omega-3, and immunity booster supplement pack for daily vitality.',
    ),
    Product(
      id: 'p10',
      title: 'Classic Lifestyle Pack',
      image: 'images.jpg',
      gallery: ['images.jpg', 'images4.jpg'],
      price: 1199,
      originalPrice: 1899,
      category: 'Beauty',
      rating: 4.3,
      reviewCount: 87,
      isFlashSale: false,
      isNewArrival: true,
      description:
          'Curated everyday essentials crafted with premium materials for modern living.',
    ),
  ];

  List<Product> get allProducts => List.unmodifiable(_products);
  List<Product> get flashSaleProducts =>
      _products.where((p) => p.isFlashSale).toList();
  List<Product> get newArrivalProducts =>
      _products.where((p) => p.isNewArrival).toList();

  // Search, Category & Sort
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ProductSort _sortBy = ProductSort.popular;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ProductSort get sortBy => _sortBy;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    _sortBy = sort;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    final list = _products.where((p) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          p.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          p.title.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sortBy) {
      case ProductSort.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSort.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSort.highestRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case ProductSort.popular:
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
    }
    return list;
  }

  // Wishlist
  final Set<String> _wishlistIds = {};

  bool isFavorite(String productId) => _wishlistIds.contains(productId);

  List<Product> get wishlistProducts =>
      _products.where((p) => _wishlistIds.contains(p.id)).toList();

  void toggleFavorite(Product product) {
    if (_wishlistIds.contains(product.id)) {
      _wishlistIds.remove(product.id);
    } else {
      _wishlistIds.add(product.id);
    }
    notifyListeners();
  }

  // Cart
  List<CartItem> get cartItems => cartList;

  int get cartItemCount =>
      cartList.fold(0, (sum, item) => sum + item.quantity);

  double get cartSubtotal =>
      cartList.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => cartList.isEmpty || cartSubtotal >= 999 ? 0 : 49;

  double get cartTotal => cartSubtotal + deliveryFee;

  void addToCart({
    Product? product,
    required String title,
    required String image,
    required String price,
    int quantity = 1,
  }) {
    final existingIndex = cartList.indexWhere((item) => item.title == title);
    if (existingIndex != -1) {
      cartList[existingIndex].quantity += quantity;
    } else {
      cartList.add(
        CartItem(
          product: product,
          title: title,
          image: image,
          price: price,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void incrementCartItem(int index) {
    if (index >= 0 && index < cartList.length) {
      cartList[index].quantity++;
      notifyListeners();
    }
  }

  void decrementCartItem(int index) {
    if (index >= 0 && index < cartList.length) {
      if (cartList[index].quantity > 1) {
        cartList[index].quantity--;
      } else {
        cartList.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeCartItem(int index) {
    if (index >= 0 && index < cartList.length) {
      cartList.removeAt(index);
      notifyListeners();
    }
  }

  void clearCart() {
    cartList.clear();
    notifyListeners();
  }

  // Orders
  List<OrderModel> get orders => orderList;

  OrderModel placeOrder({
    required List<OrderItemModel> items,
    required double totalAmount,
    required String paymentMethod,
    required String address,
    bool clearCartAfter = false,
  }) {
    final first = items.first;
    final summaryTitle = items.length == 1
        ? first.title
        : "${first.title} + ${items.length - 1} more";

    final order = OrderModel(
      title: summaryTitle,
      image: first.image,
      price: totalAmount.toStringAsFixed(0),
      paymentMethod: paymentMethod,
      address: address,
      items: List.unmodifiable(items),
    );
    orderList.insert(0, order);

    if (clearCartAfter) {
      cartList.clear();
    }

    _notifications.insert(
      0,
      AppNotification(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Order Confirmed (${order.id})',
        body:
            'Your order for $summaryTitle (₹${order.price}) via $paymentMethod has been placed.',
        time: DateTime.now(),
      ),
    );

    notifyListeners();
    return order;
  }

  void cancelOrder(String orderId) {
    final idx = orderList.indexWhere((o) => o.id == orderId);
    if (idx != -1 && orderList[idx].status != 'Delivered') {
      orderList[idx] = orderList[idx].copyWith(status: 'Cancelled');
      notifyListeners();
    }
  }

  // Notifications
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Mega Sale is Live!',
      body: 'Enjoy up to 70% OFF on Flash Sale electronics and lifestyle items.',
      time: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Free Delivery Unlocked',
      body: 'Orders above ₹999 qualify for free express delivery.',
      time: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }
}
