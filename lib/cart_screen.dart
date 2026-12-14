import 'package:ecommerce/checkout_page.dart';
import 'package:ecommerce/order_model.dart';
import 'package:ecommerce/state/app_state.dart';
import 'package:flutter/material.dart';

class CartScreen extends StatelessWidget {
  final bool embedded;
  final VoidCallback? onShopNow;

  const CartScreen({super.key, this.embedded = false, this.onShopNow});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final items = appState.cartItems;
        final bgColor = embedded ? const Color(0xff101820) : Colors.white;
        final cardColor = embedded ? const Color(0xff1C2733) : Colors.white;
        final textColor = embedded ? Colors.white : Colors.black;
        final subTextColor = embedded ? Colors.white70 : Colors.grey.shade700;

        final body = items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 76,
                        color: embedded ? Colors.white30 : Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Your Cart is Empty",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Add items to your cart to see them here.",
                        style: TextStyle(color: subTextColor),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: () {
                          if (onShopNow != null) {
                            onShopNow!();
                          } else if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(
                          "Shop Now",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 760;

                  final listWidget = ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        color: cardColor,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  "assets/image/${item.image}",
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const SizedBox(
                                    width: 72,
                                    height: 72,
                                    child: Icon(Icons.image),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "₹${item.unitPrice.toStringAsFixed(0)} × ${item.quantity} = ₹${item.totalPrice.toStringAsFixed(0)}",
                                      style: const TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        _qtyBtn(
                                          icon: Icons.remove,
                                          color: textColor,
                                          onTap: () => appState
                                              .decrementCartItem(index),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          child: Text(
                                            "${item.quantity}",
                                            style: TextStyle(
                                              color: textColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        _qtyBtn(
                                          icon: Icons.add,
                                          color: textColor,
                                          onTap: () => appState
                                              .incrementCartItem(index),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () =>
                                    appState.removeCartItem(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );

                  final summaryWidget = Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: embedded
                          ? const Color(0xff1C2733)
                          : Colors.grey.shade100,
                      borderRadius: isWide
                          ? BorderRadius.circular(20)
                          : const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _priceRow(
                            "Subtotal (${appState.cartItemCount} items)",
                            "₹${appState.cartSubtotal.toStringAsFixed(0)}",
                            subTextColor,
                            textColor,
                          ),
                          const SizedBox(height: 8),
                          _priceRow(
                            "Delivery Fee",
                            appState.deliveryFee == 0
                                ? "FREE"
                                : "₹${appState.deliveryFee.toStringAsFixed(0)}",
                            subTextColor,
                            appState.deliveryFee == 0
                                ? Colors.green
                                : textColor,
                          ),
                          const Divider(height: 22),
                          _priceRow(
                            "Total",
                            "₹${appState.cartTotal.toStringAsFixed(0)}",
                            textColor,
                            Colors.orange,
                            bold: true,
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              onPressed: () {
                                final orderItems = items
                                    .map(
                                      (e) => OrderItemModel(
                                        title: e.title,
                                        image: e.image,
                                        price: e.unitPrice,
                                        quantity: e.quantity,
                                      ),
                                    )
                                    .toList();
                                final first = items.first;
                                final summaryTitle = items.length == 1
                                    ? "${first.title} (x${first.quantity})"
                                    : "${first.title} + ${items.length - 1} more";

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CheckoutPage(
                                      title: summaryTitle,
                                      image: first.image,
                                      price: appState.cartTotal.toStringAsFixed(
                                        0,
                                      ),
                                      items: orderItems,
                                      isFromCart: true,
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                "Proceed to Checkout",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  if (isWide) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: listWidget),
                              const SizedBox(width: 20),
                              Expanded(flex: 4, child: summaryWidget),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      Expanded(child: listWidget),
                      summaryWidget,
                    ],
                  );
                },
              );

        if (embedded) {
          return Container(color: bgColor, child: body);
        }

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: const Text(
              "My Cart",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: appState.clearCart,
                  child: const Text(
                    "Clear",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }

  Widget _qtyBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  Widget _priceRow(
    String label,
    String value,
    Color labelColor,
    Color valueColor, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: bold ? 20 : 15,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
