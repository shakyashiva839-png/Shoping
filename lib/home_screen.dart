import 'dart:async';

import 'package:ecommerce/cart_screen.dart';
import 'package:ecommerce/login_screen.dart';
import 'package:ecommerce/my_order.dart';
import 'package:ecommerce/product_detail.dart';
import 'package:ecommerce/state/app_state.dart';
import 'package:ecommerce/widgets/item_banner.dart';
import 'package:ecommerce/widgets/item_category.dart';
import 'package:ecommerce/widgets/item_product.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final Color textColor;
  const HomeScreen({super.key, this.textColor = Colors.white});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppState _appState = AppState.instance;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final PageController _bannerController;
  Timer? _bannerTimer;

  int _navIndex = 0;
  int _bannerIndex = 0;

  static const List<Map<String, String>> _banners = [
    {
      "image": "assets/image/banner 1.jpg",
      "title": "Mega Electronics Sale",
      "subtitle": "Up to 50% OFF on Smart Devices",
    },
    {
      "image": "assets/image/banner 2.jpg",
      "title": "Fresh Lifestyle Drops",
      "subtitle": "New Season Arrivals",
    },
    {
      "image": "assets/image/banner 3.jpg",
      "title": "Flash Deals Everyday",
      "subtitle": "Free Delivery on orders ₹999+",
    },
  ];

  @override
  void initState() {
    super.initState();
    _bannerController = PageController(viewportFraction: 1);
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openNotificationsSheet() {
    _appState.markAllNotificationsRead();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff1C2733),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        final items = _appState.notifications;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Notifications",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        "No notifications yet",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const Divider(color: Colors.white12),
                      itemBuilder: (context, index) {
                        final n = items[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: Icon(
                              Icons.notifications_active,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            n.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            n.body,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff1C2733),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "Sort Products",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _sortTile("Most Popular", ProductSort.popular),
              _sortTile("Price: Low to High", ProductSort.priceLowToHigh),
              _sortTile("Price: High to Low", ProductSort.priceHighToLow),
              _sortTile("Highest Rated", ProductSort.highestRated),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _sortTile(String label, ProductSort sort) {
    final selected = _appState.sortBy == sort;
    return ListTile(
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? Colors.orange : Colors.white54,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.orange : Colors.white,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        _appState.setSort(sort);
        Navigator.pop(context);
      },
    );
  }

  void _logout() {
    _appState.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _badgeIcon(IconData icon, int count) {
    if (count <= 0) return Icon(icon);
    return Badge(
      label: Text("$count"),
      backgroundColor: Colors.orange,
      textColor: Colors.white,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;

            return Scaffold(
              backgroundColor: const Color(0xff101820),
              appBar: AppBar(
                backgroundColor: const Color(0xff101820),
                foregroundColor: Colors.white,
                elevation: 0,
                leading: isWide
                    ? const Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Icon(Icons.shopping_bag, color: Colors.orange),
                      )
                    : Builder(
                        builder: (context) => IconButton(
                          onPressed: () => Scaffold.of(context).openDrawer(),
                          icon: const Icon(Icons.menu, color: Colors.white),
                        ),
                      ),
                title: Text(
                  _navTitle(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  if (_navIndex == 0)
                    IconButton(
                      tooltip: "Search",
                      onPressed: () => _searchFocusNode.requestFocus(),
                      icon: const Icon(Icons.search, color: Colors.white),
                    ),
                  IconButton(
                    tooltip: "Cart",
                    onPressed: () {
                      setState(() {
                        _navIndex = 1;
                      });
                    },
                    icon: _badgeIcon(
                      Icons.shopping_bag_outlined,
                      _appState.cartItemCount,
                    ),
                  ),
                  IconButton(
                    tooltip: "Notifications",
                    onPressed: _openNotificationsSheet,
                    icon: _badgeIcon(
                      Icons.notifications_none,
                      _appState.unreadNotificationCount,
                    ),
                  ),
                ],
              ),
              drawer: isWide ? null : _buildDrawer(),
              bottomNavigationBar: isWide
                  ? null
                  : Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      child: BottomNavigationBar(
                        currentIndex: _navIndex,
                        onTap: (index) {
                          setState(() {
                            _navIndex = index;
                          });
                        },
                        backgroundColor: const Color(0xff101820),
                        selectedItemColor: Colors.orange,
                        unselectedItemColor: Colors.white54,
                        type: BottomNavigationBarType.fixed,
                        items: [
                          const BottomNavigationBarItem(
                            icon: Icon(Icons.home_filled),
                            label: "Home",
                          ),
                          BottomNavigationBarItem(
                            icon: _badgeIcon(
                              Icons.shopping_bag_outlined,
                              _appState.cartItemCount,
                            ),
                            label: "Cart",
                          ),
                          BottomNavigationBarItem(
                            icon: _badgeIcon(
                              Icons.favorite_border,
                              _appState.wishlistProducts.length,
                            ),
                            label: "Wishlist",
                          ),
                          const BottomNavigationBarItem(
                            icon: Icon(Icons.person_outline),
                            label: "Account",
                          ),
                        ],
                      ),
                    ),
              body: Row(
                children: [
                  if (isWide)
                    NavigationRail(
                      backgroundColor: const Color(0xff141E28),
                      selectedIndex: _navIndex,
                      onDestinationSelected: (index) {
                        setState(() {
                          _navIndex = index;
                        });
                      },
                      labelType: NavigationRailLabelType.all,
                      selectedIconTheme: const IconThemeData(
                        color: Colors.orange,
                      ),
                      unselectedIconTheme: const IconThemeData(
                        color: Colors.white54,
                      ),
                      selectedLabelTextStyle: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        color: Colors.white54,
                      ),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.home_filled),
                          label: Text("Home"),
                        ),
                        NavigationRailDestination(
                          icon: _badgeIcon(
                            Icons.shopping_bag_outlined,
                            _appState.cartItemCount,
                          ),
                          label: const Text("Cart"),
                        ),
                        NavigationRailDestination(
                          icon: _badgeIcon(
                            Icons.favorite_border,
                            _appState.wishlistProducts.length,
                          ),
                          label: const Text("Wishlist"),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.person_outline),
                          label: Text("Account"),
                        ),
                      ],
                    ),
                  Expanded(
                    child: IndexedStack(
                      index: _navIndex,
                      children: [
                        _buildHomeTab(constraints),
                        CartScreen(
                          embedded: true,
                          onShopNow: () => setState(() => _navIndex = 0),
                        ),
                        _buildWishlistTab(),
                        _buildAccountTab(),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _navTitle() {
    switch (_navIndex) {
      case 1:
        return "My Cart";
      case 2:
        return "Wishlist";
      case 3:
        return "My Account";
      default:
        return "E Shop";
    }
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xff101820),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.deepOrange],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.shopping_bag,
                    size: 32,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _appState.userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _appState.userEmail,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          _drawerItem(
            icon: Icons.home,
            title: "Home",
            selected: _navIndex == 0,
            onTap: () {
              Navigator.pop(context);
              setState(() => _navIndex = 0);
            },
          ),
          _drawerItem(
            icon: Icons.shopping_cart,
            title: "My Cart (${_appState.cartItemCount})",
            selected: _navIndex == 1,
            onTap: () {
              Navigator.pop(context);
              setState(() => _navIndex = 1);
            },
          ),
          _drawerItem(
            icon: Icons.favorite,
            title: "Wishlist (${_appState.wishlistProducts.length})",
            selected: _navIndex == 2,
            onTap: () {
              Navigator.pop(context);
              setState(() => _navIndex = 2);
            },
          ),
          _drawerItem(
            icon: Icons.receipt_long,
            title: "My Orders (${_appState.orders.length})",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyOrder()),
              );
            },
          ),
          _drawerItem(
            icon: Icons.person,
            title: "Profile & Settings",
            selected: _navIndex == 3,
            onTap: () {
              Navigator.pop(context);
              setState(() => _navIndex = 3);
            },
          ),
          const Divider(color: Colors.white12),
          _drawerItem(
            icon: Icons.logout,
            title: "Logout",
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    bool selected = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      tileColor: selected
          ? Colors.orange.withValues(alpha: 0.2)
          : Colors.transparent,
      leading: Icon(icon, color: selected ? Colors.orange : Colors.white),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? Colors.orange : Colors.white,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildHomeTab(BoxConstraints constraints) {
    final products = _appState.filteredProducts;
    final flashProducts = _appState.flashSaleProducts;
    final bannerHeight = constraints.maxWidth >= 760 ? 230.0 : 170.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 12),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xff23303E),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: const TextStyle(color: Colors.white),
                  onChanged: _appState.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: "Search products, categories...",
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(
                      CupertinoIcons.search,
                      color: Colors.white70,
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white70,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _appState.setSearchQuery('');
                            },
                          ),
                        IconButton(
                          tooltip: "Sort & Filter",
                          icon: const Icon(
                            Icons.filter_list,
                            color: Colors.orange,
                          ),
                          onPressed: _openSortSheet,
                        ),
                      ],
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  // Banner Carousel
                  SizedBox(
                    height: bannerHeight,
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: _banners.length,
                      onPageChanged: (value) {
                        setState(() => _bannerIndex = value);
                      },
                      itemBuilder: (context, index) {
                        final b = _banners[index];
                        return ItemBanner(
                          image: b["image"]!,
                          title: b["title"],
                          subtitle: b["subtitle"],
                          onTap: () {
                            _appState.setCategory("All");
                            _appState.setSort(ProductSort.popular);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int index = 0; index < _banners.length; index++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: _bannerIndex == index ? 24 : 8,
                          decoration: BoxDecoration(
                            color: _bannerIndex == index
                                ? Colors.orange
                                : Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Offer Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        _appState.setCategory("All");
                        _appState.setSort(ProductSort.priceLowToHigh);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Showing best deals first!"),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.orange, Colors.deepOrange],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.local_offer,
                              color: Colors.white,
                              size: 40,
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Mega Sale",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Up to 70% OFF • Tap to view deals",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Categories
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Categories",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _appState.setCategory('All'),
                          child: const Text(
                            "See All",
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 98,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: _appState.categories.length,
                      itemBuilder: (context, index) {
                        final cat = _appState.categories[index];
                        return ItemCategory(
                          title: cat.title,
                          image: cat.icon,
                          color: Color(cat.colorValue),
                          isSelected: _appState.selectedCategory == cat.title,
                          onTap: () => _appState.setCategory(cat.title),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Flash Sale
                  if (_appState.searchQuery.isEmpty &&
                      _appState.selectedCategory == 'All') ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        "🔥 Flash Sale",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 235,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        itemCount: flashProducts.length,
                        itemBuilder: (context, index) {
                          final product = flashProducts[index];
                          return SizedBox(
                            width: 170,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: ItemProduct(
                                product: product,
                                title: product.title,
                                image: product.image,
                                price: product.price.toStringAsFixed(0),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Popular / Filtered Products
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _appState.selectedCategory == 'All'
                              ? "Popular Products"
                              : "${_appState.selectedCategory} Products",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${products.length} items",
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (products.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 56,
                            color: Colors.white38,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "No matching products found",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () {
                              _searchController.clear();
                              _appState.setSearchQuery('');
                              _appState.setCategory('All');
                            },
                            child: const Text("Reset Filters"),
                          ),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: products.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.68,
                            ),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ItemProduct(
                            product: product,
                            title: product.title,
                            image: product.image,
                            price: product.price.toStringAsFixed(0),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  // New Arrivals Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        final arrivals = _appState.newArrivalProducts;
                        if (arrivals.isNotEmpty) {
                          final p = arrivals.first;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetail(
                                product: p,
                                title: p.title,
                                image: p.image,
                                price: p.price.toStringAsFixed(0),
                              ),
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 40,
                              color: Colors.orange,
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "✨ New Arrivals",
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    "Latest Fashion & Tech Collection",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black54,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWishlistTab() {
    final favs = _appState.wishlistProducts;
    if (favs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.favorite_border,
                size: 72,
                color: Colors.white30,
              ),
              const SizedBox(height: 16),
              const Text(
                "Your Wishlist is Empty",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Tap the heart icon on any product to save it here.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () => setState(() => _navIndex = 0),
                child: const Text(
                  "Explore Products",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: GridView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: favs.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final product = favs[index];
            return ItemProduct(
              product: product,
              title: product.title,
              image: product.image,
              price: product.price.toStringAsFixed(0),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAccountTab() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xff1C2733),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.orange,
                    child: Icon(Icons.person, size: 36, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _appState.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _appState.userEmail,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _appState.userPhone,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: "Edit Profile",
                    onPressed: _showEditProfileDialog,
                    icon: const Icon(Icons.edit, color: Colors.orange),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _accountCard(
              icon: Icons.receipt_long,
              title: "My Orders",
              subtitle: "${_appState.orders.length} orders placed",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyOrder()),
                );
              },
            ),
            _accountCard(
              icon: Icons.location_on_outlined,
              title: "Delivery Address",
              subtitle: _appState.userAddress,
              onTap: _showEditProfileDialog,
            ),
            Card(
              color: const Color(0xff1C2733),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_outlined,
                  color: Colors.orange,
                ),
                title: const Text(
                  "Push Notifications",
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: const Text(
                  "Order updates & flash sale alerts",
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
                activeThumbColor: Colors.orange,
                value: _appState.notificationsEnabled,
                onChanged: _appState.toggleNotifications,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xff1C2733),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: onTap,
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _appState.userName);
    final emailCtrl = TextEditingController(text: _appState.userEmail);
    final phoneCtrl = TextEditingController(text: _appState.userPhone);
    final addrCtrl = TextEditingController(text: _appState.userAddress);

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text("Edit Profile & Address"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Full Name"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: "Phone"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: addrCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: "Address"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              _appState.updateProfile(
                name: nameCtrl.text,
                email: emailCtrl.text,
                phone: phoneCtrl.text,
                address: addrCtrl.text,
              );
              Navigator.pop(dialogCtx);
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ).then((_) {
      nameCtrl.dispose();
      emailCtrl.dispose();
      phoneCtrl.dispose();
      addrCtrl.dispose();
    });
  }
}
