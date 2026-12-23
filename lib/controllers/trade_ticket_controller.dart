import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/utils/money.dart';
import '../models/order_model.dart';
import '../models/stock_model.dart';
import '../services/mock_market_feed_service.dart';
import 'portfolio_controller.dart';

enum TicketMode { instant, autoTrigger }


class TradeTicketController extends GetxController {
  TradeTicketController({
    MockMarketFeedService? marketFeed,
    PortfolioController? portfolio,
  }) : marketFeed = marketFeed ?? Get.find<MockMarketFeedService>(),
       portfolio = portfolio ?? Get.find<PortfolioController>();

  final MockMarketFeedService marketFeed;
  final PortfolioController portfolio;

  final TextEditingController quantityTextController = TextEditingController(
    text: '1',
  );
  final TextEditingController targetPriceTextController =
      TextEditingController();

  final RxString selectedSymbol = StockCatalog.all.first.symbol.obs;
  final Rx<OrderSide> side = OrderSide.buy.obs;
  final Rx<TicketMode> mode = TicketMode.instant.obs;
  final RxString rawQuantity = '1'.obs;
  final RxString rawTargetPrice = ''.obs;
  final RxString submissionError = ''.obs;
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      final sym = args['symbol'];
      if (sym is String && StockCatalog.find(sym) != null) {
        selectedSymbol.value = sym;
      }
      final argSide = args['side'];
      if (argSide is OrderSide) {
        side.value = argSide;
      }
      final argMode = args['mode'];
      if (argMode is TicketMode) {
        mode.value = argMode;
      }
    } else if (args is String && StockCatalog.find(args) != null) {
      selectedSymbol.value = args;
    }

    _seedDefaultTargetPrice();

    quantityTextController.addListener(() {
      rawQuantity.value = quantityTextController.text;
      if (submissionError.value.isNotEmpty) {
        submissionError.value = '';
      }
    });

    targetPriceTextController.addListener(() {
      rawTargetPrice.value = targetPriceTextController.text;
      if (submissionError.value.isNotEmpty) {
        submissionError.value = '';
      }
    });
  }

  @override
  void onClose() {
    quantityTextController.dispose();
    targetPriceTextController.dispose();
    super.onClose();
  }

  void _seedDefaultTargetPrice() {
    final ltp = marketFeed.ltpPaise(selectedSymbol.value);
    final pctOffset = side.value == OrderSide.buy ? -1.0 : 1.0;
    setTargetByOffsetPercent(pctOffset, basePaise: ltp);
  }

  void setSymbol(String symbol) {
    if (StockCatalog.find(symbol) == null) return;
    selectedSymbol.value = symbol;
    submissionError.value = '';
    _seedDefaultTargetPrice();
  }

  void setSide(OrderSide nextSide) {
    side.value = nextSide;
    submissionError.value = '';
    _seedDefaultTargetPrice();
  }

  void setMode(TicketMode nextMode) {
    mode.value = nextMode;
    submissionError.value = '';
    if (nextMode == TicketMode.autoTrigger && rawTargetPrice.value.isEmpty) {
      _seedDefaultTargetPrice();
    }
  }

  void setTargetByOffsetPercent(double percent, {int? basePaise}) {
    final base = basePaise ?? marketFeed.ltpPaise(selectedSymbol.value);
    final adjusted = ((base * (1 + percent / 100)) / 5).round() * 5;
    final clamped = adjusted < 100 ? 100 : adjusted;
    final formatted = (clamped / 100).toStringAsFixed(2);
    targetPriceTextController.text = formatted;
    rawTargetPrice.value = formatted;
    targetPriceTextController.selection = TextSelection.fromPosition(
      TextPosition(offset: targetPriceTextController.text.length),
    );
  }

  void setQuickQuantity(int qty) {
    quantityTextController.text = qty.toString();
    quantityTextController.selection = TextSelection.fromPosition(
      TextPosition(offset: quantityTextController.text.length),
    );
  }

  void setMaxQuantity() {
    final pricePaise = mode.value == TicketMode.autoTrigger
        ? (parseTargetPricePaise() ?? marketFeed.ltpPaise(selectedSymbol.value))
        : marketFeed.ltpPaise(selectedSymbol.value);

    if (side.value == OrderSide.buy) {
      final maxQty = pricePaise > 0
          ? portfolio.walletBalancePaise.value ~/ pricePaise
          : 0;
      setQuickQuantity(maxQty);
    } else {
      final held = portfolio.heldQuantity(selectedSymbol.value);
      setQuickQuantity(held);
    }
  }


  int? parseValidQuantity(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.contains('.') || trimmed.contains(',')) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  int? parseTargetPricePaise() {
    final paise = Money.parseToPaise(rawTargetPrice.value);
    if (paise == null || paise <= 0) return null;
    return paise;
  }


  String? validateAtPrice(int ltpPaise) {
    final trimmed = rawQuantity.value.trim();
    if (trimmed.isEmpty) {
      return 'Enter a quantity to continue.';
    }
    if (trimmed.contains('.')) {
      return 'Fractional shares are not allowed. Enter a whole number.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid whole number quantity.';
    }
    if (parsed <= 0) {
      return 'Quantity must be at least 1 share.';
    }

    final projectedPaise = Money.multiply(parsed, ltpPaise);
    if (side.value == OrderSide.buy) {
      final balance = portfolio.walletBalancePaise.value;
      if (projectedPaise > balance) {
        return 'Order value (${Money.format(projectedPaise)}) exceeds available balance (${Money.format(balance)}).';
      }
    } else {
      final held = portfolio.heldQuantity(selectedSymbol.value);
      if (held == 0) {
        return 'You do not hold any shares of ${selectedSymbol.value} to sell.';
      }
      if (parsed > held) {
        return 'Insufficient holding: trying to sell $parsed, only $held available.';
      }
    }
    return null;
  }


  String? validateAutoRule() {
    final targetPaise = parseTargetPricePaise();
    if (targetPaise == null) {
      return 'Enter a valid trigger price in ₹ (up to 2 decimal places).';
    }
    final qty = parseValidQuantity(rawQuantity.value);
    if (qty == null) {
      final trimmed = rawQuantity.value.trim();
      if (trimmed.contains('.')) {
        return 'Fractional shares are not allowed. Enter a whole number.';
      }
      return 'Enter a valid positive whole number quantity.';
    }

    final estValue = Money.multiply(qty, targetPaise);
    if (side.value == OrderSide.buy &&
        estValue > portfolio.walletBalancePaise.value) {
      return 'Estimated trigger value (${Money.format(estValue)}) exceeds available balance (${Money.format(portfolio.walletBalancePaise.value)}).';
    }
    if (side.value == OrderSide.sell) {
      final held = portfolio.heldQuantity(selectedSymbol.value);
      if (qty > held) {
        return 'Note: You currently hold $held share${held == 1 ? '' : 's'} of ${selectedSymbol.value}.';
      }
    }
    return null;
  }

  int projectedOrderValuePaise(int ltpPaise) {
    final qty = parseValidQuantity(rawQuantity.value);
    if (qty == null) return 0;
    return Money.multiply(qty, ltpPaise);
  }

  int projectedAutoValuePaise() {
    final qty = parseValidQuantity(rawQuantity.value);
    final target = parseTargetPricePaise();
    if (qty == null || target == null) return 0;
    return Money.multiply(qty, target);
  }

  Future<void> submitOrder() async {
    if (isSubmitting.value) return;

    final currentLtp = marketFeed.ltpPaise(selectedSymbol.value);
    final error = validateAtPrice(currentLtp);
    if (error != null) {
      submissionError.value = error;
      return;
    }

    final qty = parseValidQuantity(rawQuantity.value)!;
    isSubmitting.value = true;
    final result = await portfolio.executeOrder(
      symbol: selectedSymbol.value,
      side: side.value,
      quantity: qty,
    );
    isSubmitting.value = false;

    if (result.order == null) {
      submissionError.value = result.error ?? 'Order could not be placed.';
      return;
    }

    Get.offNamed(AppRoutes.orderConfirmation, arguments: result.order);
  }

  Future<void> submitAutoRule() async {
    if (isSubmitting.value) return;

    final error = validateAutoRule();
    if (error != null && !error.startsWith('Note:')) {
      submissionError.value = error;
      return;
    }

    final qty = parseValidQuantity(rawQuantity.value)!;
    final targetPaise = parseTargetPricePaise()!;

    isSubmitting.value = true;
    final result = await portfolio.createAutoRule(
      symbol: selectedSymbol.value,
      side: side.value,
      targetPricePaise: targetPaise,
      quantity: qty,
    );
    isSubmitting.value = false;

    if (result.rule == null) {
      submissionError.value = result.error ?? 'Could not save auto rule.';
      return;
    }

    final isBuy = side.value == OrderSide.buy;
    Get.snackbar(
      isBuy ? 'Auto Buy Rule Armed' : 'Auto Sell Rule Armed',
      'Will ${isBuy ? 'BUY' : 'SELL'} $qty ${selectedSymbol.value} when LTP ${isBuy ? '≤' : '≥'} ${Money.format(targetPaise)}.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.forestDark,
      colorText: Colors.white,
      margin: const EdgeInsets.all(14),
    );
  }
}
