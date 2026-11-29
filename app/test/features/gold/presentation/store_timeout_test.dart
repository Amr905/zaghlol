import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:zaghlol/features/gold/presentation/gold_ui_ports.dart';

void main() {
  testWidgets('withStoreTimeout throws TimeoutException offline', (
    tester,
  ) async {
    final never = Completer<int>().future;
    Object? error;
    unawaited(
      withStoreTimeout(never).then((_) {}, onError: (Object e) => error = e),
    );
    await tester.pump(goldStoreTimeout + const Duration(seconds: 1));
    expect(error, isA<TimeoutException>());
  });

  testWidgets('goldOffersProvider ends in the error state when the store '
      'never answers (prices failed)', (tester) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        goldProductQueryProvider.overrideWithValue(
          (_) => Completer<ProductDetailsResponse>().future,
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(goldOffersProvider, (_, _) {});
    addTearDown(sub.close);
    expect(container.read(goldOffersProvider).isLoading, isTrue);
    await tester.pump(goldStoreTimeout + const Duration(seconds: 1));
    final state = container.read(goldOffersProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<TimeoutException>());
  });

  testWidgets('BUG-015: with the default container (automatic retry on) the '
      'failed state stays; it never goes back to loading', (tester) async {
    var calls = 0;
    final container = ProviderContainer(
      overrides: [
        goldProductQueryProvider.overrideWithValue((_) {
          calls++;
          return Completer<ProductDetailsResponse>().future;
        }),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(goldOffersProvider, (_, _) {});
    addTearDown(sub.close);
    await tester.pump(goldStoreTimeout + const Duration(seconds: 1));
    expect(container.read(goldOffersProvider).hasError, isTrue);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
      final state = container.read(goldOffersProvider);
      expect(state.isLoading, isFalse, reason: 'second ${i + 1}');
      expect(state.hasError, isTrue);
    }
    expect(calls, 1);
  });

  test('T-370: only monthly and yearly are requested; a lifetime product is '
      'never offered even if the store returned one', () async {
    Set<String>? asked;
    ProductDetails product(String id) => ProductDetails(
      id: id,
      title: id,
      description: id,
      price: 'EGP 1',
      rawPrice: 1,
      currencyCode: 'EGP',
    );
    final container = ProviderContainer(
      overrides: [
        goldProductQueryProvider.overrideWithValue((ids) async {
          asked = ids;
          return ProductDetailsResponse(
            productDetails: [
              product('zaghlol_gold_monthly'),
              product('zaghlol_gold_yearly'),
              product('zaghlol_gold_lifetime'),
            ],
            notFoundIDs: const [],
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    final offers = await container.read(goldOffersProvider.future);
    expect(asked, {'zaghlol_gold_monthly', 'zaghlol_gold_yearly'});
    expect(offers.map((o) => o.plan), [GoldPlan.monthly, GoldPlan.yearly]);
  });
}
