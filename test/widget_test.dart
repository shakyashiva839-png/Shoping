import 'package:ecommerce/home_screen.dart';
import 'package:ecommerce/login_screen.dart';
import 'package:ecommerce/order_model.dart';
import 'package:ecommerce/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    final state = AppState.instance;
    state.clearCart();
    state.setSearchQuery('');
    state.setCategory('All');
  });

  test('AppState cart, search, wishlist, and order flow works', () {
    final state = AppState.instance;
    final product = state.allProducts.first;

    // Add to cart
    state.addToCart(
      product: product,
      title: product.title,
      image: product.image,
      price: product.price.toStringAsFixed(0),
      quantity: 2,
    );
    expect(state.cartItemCount, 2);
    expect(state.cartSubtotal, product.price * 2);

    // Wishlist toggle
    state.toggleFavorite(product);
    expect(state.isFavorite(product.id), isTrue);
    state.toggleFavorite(product);
    expect(state.isFavorite(product.id), isFalse);

    // Search filter
    state.setSearchQuery('Laptop');
    expect(state.filteredProducts.any((p) => p.title.contains('Laptop')), isTrue);
    state.setSearchQuery('');

    // Place order from cart
    final order = state.placeOrder(
      items: [
        OrderItemModel(
          title: product.title,
          image: product.image,
          price: product.price,
          quantity: 2,
        ),
      ],
      totalAmount: state.cartTotal,
      paymentMethod: 'Google Pay',
      address: 'Test Address',
      clearCartAfter: true,
    );

    expect(state.cartItemCount, 0);
    expect(state.orders.any((o) => o.id == order.id), isTrue);
  });

  testWidgets('LoginScreen validates empty fields and allows guest login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('LOGIN'));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('HomeScreen adapts between narrow and wide layouts', (
    WidgetTester tester,
  ) async {
    // Narrow mobile layout
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    // Wide tablet/desktop layout
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });
}
