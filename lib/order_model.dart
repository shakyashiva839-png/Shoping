class OrderItemModel {
  final String title;
  final String image;
  final double price;
  final int quantity;

  const OrderItemModel({
    required this.title,
    required this.image,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;
}

class OrderModel {
  final String id;
  final String title;
  final String image;
  final String price;
  final String status;
  final String paymentMethod;
  final String address;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    String? id,
    required this.title,
    required this.image,
    required this.price,
    this.status = "Order Placed",
    this.paymentMethod = "Google Pay",
    this.address = "",
    DateTime? createdAt,
    this.items = const [],
  })  : id = id ?? "ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}",
        createdAt = createdAt ?? DateTime.now();

  OrderModel copyWith({String? status}) {
    return OrderModel(
      id: id,
      title: title,
      image: image,
      price: price,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      address: address,
      createdAt: createdAt,
      items: items,
    );
  }
}
