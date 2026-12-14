import 'package:ecommerce/order_model.dart';
import 'package:ecommerce/payment_success.dart';
import 'package:ecommerce/state/app_state.dart';
import 'package:flutter/material.dart';

class CheckoutPage extends StatefulWidget {
  final String title;
  final String price;
  final String image;
  final List<OrderItemModel>? items;
  final bool isFromCart;

  const CheckoutPage({
    super.key,
    required this.title,
    required this.price,
    required this.image,
    this.items,
    this.isFromCart = false,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _payment = "Google Pay";

  @override
  void initState() {
    super.initState();
    final state = AppState.instance;
    _nameController.text = state.userName;
    _phoneController.text = state.userPhone;
    _addressController.text = state.userAddress;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final totalVal = double.tryParse(widget.price) ?? 0;
    final orderItems =
        widget.items ??
        [
          OrderItemModel(
            title: widget.title,
            image: widget.image,
            price: totalVal,
            quantity: 1,
          ),
        ];

    final order = AppState.instance.placeOrder(
      items: orderItems,
      totalAmount: totalVal,
      paymentMethod: _payment,
      address: "${_nameController.text.trim()}, ${_phoneController.text.trim()}\n${_addressController.text.trim()}",
      clearCartAfter: widget.isFromCart,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSuccess(
          payment: _payment,
          orderId: order.id,
          total: order.price,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Checkout",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          final addressAndPayment = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Delivery Details",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Recipient Name",
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Name is required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Phone Number",
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) => (v == null || v.trim().length < 7)
                    ? "Enter a valid phone number"
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "Full Delivery Address",
                  hintText: "House no, street, city, pincode",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) => (v == null || v.trim().length < 8)
                    ? "Please enter a complete delivery address"
                    : null,
              ),
              const SizedBox(height: 24),
              const Text(
                "Payment Method",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _paymentBox(
                "Google Pay",
                assetIcon: "assets/icons/gpay.png",
                fallbackIcon: Icons.account_balance_wallet,
              ),
              _paymentBox(
                "PhonePe",
                fallbackIcon: Icons.qr_code_2,
              ),
              _paymentBox(
                "Paytm",
                assetIcon: "assets/icons/paytm.png",
                fallbackIcon: Icons.wallet,
              ),
              _paymentBox(
                "Credit / Debit Card",
                fallbackIcon: Icons.credit_card,
              ),
              _paymentBox(
                "Net Banking",
                fallbackIcon: Icons.account_balance,
              ),
              _paymentBox(
                "Cash On Delivery",
                fallbackIcon: Icons.local_shipping_outlined,
              ),
            ],
          );

          final summaryColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Order Summary",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      "assets/image/${widget.image}",
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.shopping_bag),
                    ),
                  ),
                  title: Text(
                    widget.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "₹${widget.price}",
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Items Total"),
                        Text("₹${widget.price}"),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Delivery"),
                        Text("FREE", style: TextStyle(color: Colors.green)),
                      ],
                    ),
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Payable",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          "₹${widget.price}",
                          style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: _placeOrder,
                  child: Text(
                    "Place Order • ₹${widget.price}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: addressAndPayment),
                            const SizedBox(width: 28),
                            Expanded(flex: 4, child: summaryColumn),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            summaryColumn,
                            const SizedBox(height: 26),
                            addressAndPayment,
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _paymentBox(
    String name, {
    String? assetIcon,
    required IconData fallbackIcon,
  }) {
    final selected = _payment == name;
    return GestureDetector(
      onTap: () => setState(() => _payment = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.orange.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.orange : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            if (assetIcon != null)
              Image.asset(
                assetIcon,
                width: 34,
                height: 34,
                errorBuilder: (_, _, _) =>
                    Icon(fallbackIcon, size: 32, color: Colors.orange),
              )
            else
              Icon(fallbackIcon, size: 32, color: Colors.orange),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: Colors.green)
            else
              Icon(Icons.circle_outlined, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
