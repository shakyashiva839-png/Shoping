import 'package:ecommerce/models/product.dart';

class CartItem {
  final Product? product;
  final String title;
  final String image;
  final String price;
  int quantity;

  CartItem({
    this.product,
    required this.title,
    required this.image,
    required this.price,
    this.quantity = 1,
  });

  double get unitPrice => double.tryParse(price) ?? 0;
  double get totalPrice => unitPrice * quantity;
}

List<CartItem> cartList = [];
