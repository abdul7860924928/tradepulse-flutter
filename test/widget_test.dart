import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_pulse/app/utils/money.dart';
import 'package:trade_pulse/controllers/add_funds_controller.dart';
import 'package:trade_pulse/controllers/portfolio_controller.dart';
import 'package:trade_pulse/controllers/watchlist_controller.dart';
import 'package:trade_pulse/models/auto_trade_rule_model.dart';
import 'package:trade_pulse/models/holding_model.dart';
import 'package:trade_pulse/models/order_model.dart';
import 'package:trade_pulse/models/stock_model.dart';
import 'package:trade_pulse/services/mock_market_feed_service.dart';
import 'package:trade_pulse/services/storage_service.dart';
import 'package:trade_pulse/views/widgets/stock_quote_row.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Money exact integer-paise arithmetic & formatting', () {
    test('avoids floating-point drift on decimal multiplication', () {
      // Classic float bug: 19.99 * 3 = 59.970000000000006 in naive double math.
      expect(Money.multiply(3, 1999), 5997);
      expect(Money.format(Money.multiply(3, 1999)), '₹59.97');

      // 0.10 + 0.20 == 0.30 exactly
      expect(Money.format(10 + 20), '₹0.30');
    });

    test('formats Indian grouping and signs properly', () {
      expect(Money.format(50000000), '₹5,00,000.00');
      expect(Money.format(123456789), '₹12,34,567.89');
      expect(Money.format(124050, showSign: true), '+₹1,240.50');
      expect(Money.format(-32075, showSign: true), '-₹320.75');
      expect(Money.formatPercent(245, 10000), '+2.45%');
      expect(Money.formatPercent(-82, 10000), '-0.82%');
      expect(Money.formatPercent(100, 0), '0.00%');
    });

    test('roundDiv rounds half away from zero without overflow', () {
      expect(Money.roundDiv(5, 2), 3);
      expect(Money.roundDiv(-5, 2), -3);
      expect(Money.roundDiv(0, 7), 0);
    });

    test(
      'parseToPaise converts rupee strings without floating-point drift',
      () {
        expect(Money.parseToPaise('1250'), 125000);
        expect(Money.parseToPaise('1250.5'), 125050);
        expect(Money.parseToPaise('₹1,250.75'), 125075);
        expect(Money.parseToPaise('19.99'), 1999);
        expect(Money.parseToPaise('12.345'), isNull);
        expect(Money.parseToPaise('-10'), isNull);
        expect(Money.parseToPaise('abc'), isNull);
      },
    );
  });

  group('WatchlistController CRUD & persistence', () {
    late StorageService storage;
    late WatchlistController wlCtrl;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      storage = StorageService().initWith(prefs);
      wlCtrl = WatchlistController(storage: storage);
      wlCtrl.loadForUser('tester@tradepulse.app');
    });

    test('seeds starter watchlists with shared HDFCBANK across both', () {
      expect(wlCtrl.watchlists.length, 2);
      expect(wlCtrl.watchlists[0].symbols.contains('HDFCBANK'), isTrue);
      expect(wlCtrl.watchlists[1].symbols.contains('HDFCBANK'), isTrue);
    });

    test(
      'create, rename, add, reorder, remove, delete persist across restart',
      () async {
        expect(wlCtrl.createWatchlist('IT Picks'), isNull);
        final itId = wlCtrl.activeWatchlist!.id;

        wlCtrl.addSymbol(itId, 'TCS');
        wlCtrl.addSymbol(itId, 'INFY');
        wlCtrl.addSymbol(itId, 'RELIANCE');
        // Reorder RELIANCE (index 2) to index 0
        wlCtrl.reorderSymbols(itId, 2, 0);
        expect(wlCtrl.activeWatchlist!.symbols, ['RELIANCE', 'TCS', 'INFY']);

        expect(wlCtrl.renameWatchlist(itId, 'Core Leaders'), isNull);
        wlCtrl.removeSymbol(itId, 'TCS');
        expect(wlCtrl.activeWatchlist!.symbols, ['RELIANCE', 'INFY']);

        // Simulate restart with fresh controller reading same SharedPreferences
        final restarted = WatchlistController(storage: storage);
        restarted.loadForUser('tester@tradepulse.app');
        final reloaded = restarted.watchlists.firstWhere((w) => w.id == itId);
        expect(reloaded.name, 'Core Leaders');
        expect(reloaded.symbols, ['RELIANCE', 'INFY']);

        restarted.deleteWatchlist(itId);
        expect(restarted.watchlists.any((w) => w.id == itId), isFalse);
      },
    );
  });

  group('PortfolioController trading, exact P&L, sorting & persistence', () {
    late StorageService storage;
    late MockMarketFeedService feed;
    late PortfolioController portfolio;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      storage = StorageService().initWith(prefs);
      feed = MockMarketFeedService(autoStart: false)..initForTest();
      portfolio = PortfolioController(marketFeed: feed, storage: storage);
      portfolio.onInit();
      portfolio.loadForUser('trader@tradepulse.app');
    });

    tearDown(() {
      portfolio.onClose();
    });

    test(
      'buy updates balance & weighted average cost; sell removes at zero',
      () async {
        feed.applyPriceOverride('RELIANCE', 100025); // ₹1,000.25
        final buy1 = await portfolio.executeOrder(
          symbol: 'RELIANCE',
          side: OrderSide.buy,
          quantity: 2,
        );
        expect(buy1.error, isNull);
        expect(portfolio.walletBalancePaise.value, 50000000 - 200050);

        // Buy 2 more at ₹1,001.75
        feed.applyPriceOverride('RELIANCE', 100175);
        final buy2 = await portfolio.executeOrder(
          symbol: 'RELIANCE',
          side: OrderSide.buy,
          quantity: 2,
        );
        expect(buy2.error, isNull);

        final holding = portfolio.holdingFor('RELIANCE')!;
        expect(holding.quantity, 4);
        expect(holding.totalInvestedPaise, 200050 + 200350);
        expect(holding.avgCostPaise, 100100); // Exact ₹1,001.00 average

        // Selling more than held is blocked
        final badSell = await portfolio.executeOrder(
          symbol: 'RELIANCE',
          side: OrderSide.sell,
          quantity: 5,
        );
        expect(badSell.order, isNull);
        expect(badSell.error, isNotNull);

        // Sell all 4 shares -> holding removed
        final sellAll = await portfolio.executeOrder(
          symbol: 'RELIANCE',
          side: OrderSide.sell,
          quantity: 4,
        );
        expect(sellAll.error, isNull);
        expect(portfolio.holdingFor('RELIANCE'), isNull);
        expect(portfolio.orders.length, 3);
      },
    );

    test(
      'blocks zero/negative quantity and insufficient balance orders',
      () async {
        final zero = await portfolio.executeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 0,
        );
        expect(zero.order, isNull);

        final neg = await portfolio.executeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: -3,
        );
        expect(neg.order, isNull);

        feed.applyPriceOverride('TCS', 400000); // ₹4,000.00
        final tooBig = await portfolio.executeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 200, // ₹8,00,000 > ₹5,00,000 balance
        );
        expect(tooBig.order, isNull);
        expect(tooBig.error, contains('Insufficient balance'));
      },
    );

    test(
      'aggregate summary equals exact sum of rows & reorders live on P&L cross',
      () async {
        feed.applyPriceOverride('INFY', 100000); // ₹1,000.00
        feed.applyPriceOverride('ITC', 50000); // ₹500.00

        await portfolio.executeOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          quantity: 10,
        );
        await portfolio.executeOrder(
          symbol: 'ITC',
          side: OrderSide.buy,
          quantity: 10,
        );

        // INFY gains +₹500, ITC drops -₹200 -> default P&L desc: [INFY, ITC]
        feed.applyPriceOverride('INFY', 105000);
        feed.applyPriceOverride('ITC', 48000);
        expect(portfolio.sortedHoldingSymbols, ['INFY', 'ITC']);

        // Now ITC surges +₹1,000 while INFY drops -₹100 -> must reorder to [ITC, INFY]
        feed.applyPriceOverride('ITC', 60000);
        feed.applyPriceOverride('INFY', 99000);
        expect(portfolio.sortedHoldingSymbols, ['ITC', 'INFY']);

        // Exact sum invariant
        var sumInvested = 0;
        var sumCurrent = 0;
        var sumPnl = 0;
        for (final HoldingModel h in portfolio.holdingsMap.values) {
          final ltp = feed.ltpPaise(h.symbol);
          sumInvested += h.totalInvestedPaise;
          sumCurrent += h.currentValuePaise(ltp);
          sumPnl += h.pnlPaise(ltp);
        }
        expect(portfolio.totalInvestedPaise.value, sumInvested);
        expect(portfolio.totalCurrentValuePaise.value, sumCurrent);
        expect(portfolio.totalPnlPaise.value, sumPnl);
        expect(portfolio.totalPnlPaise.value, sumCurrent - sumInvested);

        // Verify persistence across simulated app restart
        final restarted = PortfolioController(
          marketFeed: feed,
          storage: storage,
        );
        restarted.onInit();
        restarted.loadForUser('trader@tradepulse.app');
        expect(restarted.holdingsMap.length, 2);
        expect(restarted.orders.length, 2);
        expect(
          restarted.walletBalancePaise.value,
          portfolio.walletBalancePaise.value,
        );
        restarted.onClose();
      },
    );

    test(
      'Auto Buy triggers when LTP drops <= target and never double-fires',
      () async {
        feed.applyPriceOverride('RELIANCE', 130000); // ₹1,300.00
        final created = await portfolio.createAutoRule(
          symbol: 'RELIANCE',
          side: OrderSide.buy,
          targetPricePaise: 125000, // ₹1,250.00
          quantity: 2,
        );
        expect(created.error, isNull);
        expect(portfolio.activeAutoRuleCount, 1);
        expect(portfolio.heldQuantity('RELIANCE'), 0);

        // Tick above target -> stays active
        feed.applyPriceOverride('RELIANCE', 126000);
        expect(portfolio.activeAutoRuleCount, 1);
        expect(portfolio.heldQuantity('RELIANCE'), 0);

        // Tick hits target -> executes Auto Buy once
        feed.applyPriceOverride('RELIANCE', 124500);
        expect(portfolio.heldQuantity('RELIANCE'), 2);
        expect(portfolio.activeAutoRuleCount, 0);
        expect(portfolio.autoRules.first.status, AutoRuleStatus.triggered);
        expect(portfolio.autoRules.first.executedPricePaise, 124500);

        // Subsequent lower tick must NOT double-execute
        feed.applyPriceOverride('RELIANCE', 123000);
        expect(portfolio.heldQuantity('RELIANCE'), 2);
        expect(portfolio.orders.length, 1);
      },
    );

    test('Auto Sell triggers when LTP rises >= target and handles insufficient qty', () async {
      feed.applyPriceOverride('SBIN', 80000); // ₹800.00
      await portfolio.executeOrder(
        symbol: 'SBIN',
        side: OrderSide.buy,
        quantity: 5,
      );

      final sellRule = await portfolio.createAutoRule(
        symbol: 'SBIN',
        side: OrderSide.sell,
        targetPricePaise: 85000, // ₹850.00
        quantity: 3,
      );
      expect(sellRule.error, isNull);

      feed.applyPriceOverride('SBIN', 85500);
      expect(portfolio.heldQuantity('SBIN'), 2);
      expect(portfolio.autoRules.first.status, AutoRuleStatus.triggered);
      expect(portfolio.autoRules.first.executedPricePaise, 85500);

      // Rule for more than remaining 2 shares marks failed cleanly
      final failRule = await portfolio.createAutoRule(
        symbol: 'SBIN',
        side: OrderSide.sell,
        targetPricePaise: 85000,
        quantity: 4,
      );
      expect(failRule.rule!.status, AutoRuleStatus.failed);
      expect(portfolio.heldQuantity('SBIN'), 2);
    });

    test('AddFundsController validates UPI/amount accurately', () {
      final addCtrl = AddFundsController(portfolio: portfolio);
      addCtrl.onInit();

      addCtrl.amountTextController.text = '50';
      expect(addCtrl.validateForm(), contains('Minimum'));

      addCtrl.amountTextController.text = '25000';
      addCtrl.upiIdController.text = 'invalid-upi';
      expect(addCtrl.validateForm(), contains('UPI ID'));

      addCtrl.upiIdController.text = 'trader@okaxis';
      expect(addCtrl.validateForm(), isNull);
      expect(addCtrl.parsedAmountPaise, 2500000);

      addCtrl.onClose();
    });
  });

  testWidgets(
    'StockQuoteRow updates live price in place when its symbol ticks',
    (tester) async {
      Get.reset();
      final feed = MockMarketFeedService(autoStart: false)..initForTest();
      Get.put<MockMarketFeedService>(feed, permanent: true);

      feed.applyPriceOverride('RELIANCE', 125000);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockQuoteRow(symbol: 'RELIANCE', onTap: () {}),
          ),
        ),
      );

      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('₹1,250.00'), findsOneWidget);
      expect(StockCatalog.all.length, 10);

      // Emit live tick and verify in-place price update
      feed.applyPriceOverride('RELIANCE', 126550);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('₹1,265.50'), findsOneWidget);

      Get.reset();
    },
  );
}
