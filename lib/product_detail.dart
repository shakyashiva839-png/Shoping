import 'package:ecommerce/cart_screen.dart';
import 'package:ecommerce/checkout_page.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/order_model.dart';
import 'package:ecommerce/state/app_state.dart';
import 'package:flutter/material.dart';

class ProductDetail extends StatefulWidget {
  final Product? product;
  final String title;
  final String image;
  final String price;

  const ProductDetail({
    super.key,
    this.product,
    required this.title,
    required this.image,
    required this.price,
  });

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  final AppState _appState = AppState.instance;
  int _quantity = 1;
  int _imageIndex = 0;

  Product get _resolvedProduct {
    if (widget.product != null) return widget.product!;
    return _appState.allProducts.firstWhere(
      (p) => p.title == widget.title,
      orElse: () => Product(
        id: widget.title,
        title: widget.title,
        image: widget.image,
        price: double.tryParse(widget.price) ?? 0,
        originalPrice: double.tryParse(widget.price) ?? 0,
        category: 'General',
        description:
            'Premium quality product with durable materials and fast delivery available.',
      ),
    );
  }

  void _addCart() {
    final prod = _resolvedProduct;
    _appState.addToCart(
      product: prod,
      title: widget.title,
      image: widget.image,
      price: widget.price,
      quantity: _quantity,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$_quantity × ${widget.title} added to cart"),
        action: SnackBarAction(
          label: "View Cart",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }

  void _buyNow() {
    final unitPrice = double.tryParse(widget.price) ?? 0;
    final total = unitPrice * _quantity;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          title: "${widget.title} (x$_quantity)",
          image: widget.image,
          price: total.toStringAsFixed(0),
          items: [
            OrderItemModel(
              title: widget.title,
              image: widget.image,
              price: unitPrice,
              quantity: _quantity,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prod = _resolvedProduct;
    final images = prod.images;
    final unitPrice = double.tryParse(widget.price) ?? prod.price;
    final total = unitPrice * _quantity;
    final similarProducts = _appState.allProducts
        .where((p) => p.id != prod.id)
        .take(5)
        .toList();

    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final isFav = _appState.isFavorite(prod.id);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Product Details",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _appState.toggleFavorite(prod),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.black,
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: _appState.cartItemCount > 0
                    ? Badge(
                        label: Text("${_appState.cartItemCount}"),
                        backgroundColor: Colors.orange,
                        child: const Icon(
                          Icons.shopping_cart,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.shopping_cart, color: Colors.black),
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isWide)
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _buildGallery(images, height: 390),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 6,
                                  child: _buildInfoSection(prod, total),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          _buildGallery(images, height: 320),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: _buildInfoSection(prod, total),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            "Similar Products",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 190,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: similarProducts.length,
                            itemBuilder: (context, index) {
                              final item = similarProducts[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetail(
                                        product: item,
                                        title: item.title,
                                        image: item.image,
                                        price: item.price.toStringAsFixed(0),
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 145,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Image.asset(
                                          "assets/image/${item.image}",
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            Text(
                                              "₹${item.price.toStringAsFixed(0)}",
                                              style: const TextStyle(
                                                color: Colors.orange,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildGallery(List<String> images, {required double height}) {
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            itemCount: images.length,
            onPageChanged: (idx) => setState(() => _imageIndex = idx),
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  "assets/image/${images[index]}",
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(Icons.image_not_supported, size: 60),
                  ),
                ),
              );
            },
          ),
        ),
        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (i) {
              final active = i == _imageIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                height: 8,
                width: active ? 22 : 8,
                decoration: BoxDecoration(
                  color: active ? Colors.orange : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
      ],
    );
  }

  Widget _buildInfoSection(Product prod, double total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            prod.category,
            style: const TextStyle(
              color: Colors.deepOrange,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.title,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.orange, size: 20),
            const SizedBox(width: 4),
            Text(
              "${prod.rating}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 6),
            Text(
              "(${prod.reviewCount} reviews)",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "₹${total.toStringAsFixed(0)}",
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10),
            if (prod.originalPrice > prod.price)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  "₹${(prod.originalPrice * _quantity).toStringAsFixed(0)}",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            if (prod.discountPercent > 0) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  "${prod.discountPercent}% OFF",
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Text(
          prod.description,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Quantity",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (_quantity > 1) {
                        setState(() => _quantity--);
                      }
                    },
                    icon: const Icon(Icons.remove),
                  ),
                  Text(
                    "$_quantity",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _addCart,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange, width: 1.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    "Add To Cart",
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: _buyNow,
                  child: const Text(
                    "Buy Now",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
