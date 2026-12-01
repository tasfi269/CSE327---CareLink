import 'package:frontend/features/cart/screens/cart_screen.dart';
import 'package:frontend/features/cart/services/cart_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    CartService.instance.restoreSampleItems();
  });

  test('Standalone CartService calculates totals, free delivery & promo codes', () {
    final cart = CartService.instance;
    expect(cart.distinctItemCount, 3);
    expect(cart.totalItemCount, 4);
    expect(cart.subtotal, 191);
    expect(cart.deliveryFee, 50);
    expect(cart.total, 241);

    expect(cart.applyPromoCode('CARELINK10'), isNull);
    expect(cart.discount, 19);
    expect(cart.total, 222);

    cart.increment('med-nasalin-spray');
    cart.increment('med-nasalin-spray');
    expect(cart.deliveryFee, 0);
  });

  testWidgets(
      'Standalone CartScreen renders mobile layout without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: CartScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Your Cart (3 items)'), findsOneWidget);
    expect(find.text('Napa 500 mg'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('You May Also Need'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Proceed to Checkout'), findsOneWidget);
    expect(find.text('Secure Payment'), findsOneWidget);
    expect(find.text('Fast Delivery'), findsOneWidget);
    expect(find.text('ORS Powder'), findsOneWidget);
  });
}
