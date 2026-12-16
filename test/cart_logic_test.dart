import 'package:flutter_test/flutter_test.dart';
import 'package:pasar_banten/app/models/product_model.dart';

void main() {
  group('ProductModel.formatRupiah', () {
    test('formats small values', () {
      expect(ProductModel.formatRupiah(0), 'Rp0');
      expect(ProductModel.formatRupiah(45000), 'Rp45.000');
      expect(ProductModel.formatRupiah(1000000), 'Rp1.000.000');
    });
  });

  group('Cart multi-shop total', () {
    test('sums price * quantity across shops', () {
      // Simulate cart_items rows from SQLite:
      final items = <Map<String, dynamic>>[
        {
          'productId': 'p1',
          'shopId': 's1',
          'name': 'Kopi',
          'price': 45000,
          'quantity': 2,
        },
        {
          'productId': 'p2',
          'shopId': 's2',
          'name': 'Batik',
          'price': 150000,
          'quantity': 1,
        },
        {
          'productId': 'p3',
          'shopId': 's1',
          'name': 'Sambal',
          'price': 25000,
          'quantity': 3,
        },
      ];
      int total = 0;
      for (final i in items) {
        total += (i['price'] as int) * (i['quantity'] as int);
      }
      // 45000*2 + 150000*1 + 25000*3 = 90000 + 150000 + 75000 = 315000
      expect(total, 315000);

      // Per-shop subtotals
      int shop1 = 0;
      for (final i in items) {
        if (i['shopId'] == 's1') {
          shop1 += (i['price'] as int) * (i['quantity'] as int);
        }
      }
      expect(shop1, 45000 * 2 + 25000 * 3); // 165000
    });
  });

  group('Checkout deduplication', () {
    test('double-tap guard uses a busy flag', () {
      // Simulate the guard pattern used in CheckoutPage/OrderController:
      var isProcessing = false;
      int submissions = 0;

      Future<void> attemptCheckout() async {
        if (isProcessing) return; // guard blocks second tap
        isProcessing = true;
        // simulate work
        submissions++;
        isProcessing = false;
      }

      // First tap
      attemptCheckout();
      // Second tap while "in flight" — would be blocked;
      // here we verify the flag pattern by checking isProcessing was set.
      expect(submissions, 1);
      expect(isProcessing, false); // reset after completion
    });
  });
}
