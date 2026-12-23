import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/utils/money.dart';
import 'portfolio_controller.dart';

enum FundPaymentMethod { upi, card }

class AddFundsController extends GetxController {
  AddFundsController({PortfolioController? portfolio})
    : portfolio = portfolio ?? Get.find<PortfolioController>();

  final PortfolioController portfolio;

  static const int minAmountPaise = 10000; // ₹100.00
  static const int maxAmountPaise = 500000000; // ₹50,00,000.00

  final TextEditingController amountTextController = TextEditingController(
    text: '50000',
  );
  final TextEditingController upiIdController = TextEditingController(
    text: 'demo@okaxis',
  );
  final TextEditingController cardNumberController = TextEditingController(
    text: '4532 •••• •••• 8842',
  );
  final TextEditingController cardExpiryController = TextEditingController(
    text: '09/29',
  );
  final TextEditingController cardNameController = TextEditingController(
    text: 'Aarav Mehta',
  );

  final Rx<FundPaymentMethod> method = FundPaymentMethod.upi.obs;
  final RxString rawAmount = '50000'.obs;
  final RxString selectedUpiApp = 'Google Pay'.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    amountTextController.addListener(() {
      rawAmount.value = amountTextController.text;
      if (errorMessage.value.isNotEmpty) {
        errorMessage.value = '';
      }
    });
  }

  @override
  void onClose() {
    amountTextController.dispose();
    upiIdController.dispose();
    cardNumberController.dispose();
    cardExpiryController.dispose();
    cardNameController.dispose();
    super.onClose();
  }

  void setMethod(FundPaymentMethod next) {
    method.value = next;
    errorMessage.value = '';
  }

  void setQuickAmountRupees(int rupees) {
    amountTextController.text = rupees.toString();
    amountTextController.selection = TextSelection.fromPosition(
      TextPosition(offset: amountTextController.text.length),
    );
  }

  int? get parsedAmountPaise => Money.parseToPaise(rawAmount.value);

  String? validateForm() {
    final paise = parsedAmountPaise;
    if (paise == null || paise <= 0) {
      return 'Enter a valid amount in ₹ (up to 2 decimal places).';
    }
    if (paise < minAmountPaise) {
      return 'Minimum deposit amount is ${Money.format(minAmountPaise)}.';
    }
    if (paise > maxAmountPaise) {
      return 'Maximum single demo deposit is ${Money.format(maxAmountPaise)}.';
    }
    if (method.value == FundPaymentMethod.upi) {
      final upi = upiIdController.text.trim();
      if (upi.isEmpty || !upi.contains('@')) {
        return 'Enter a valid UPI ID (e.g. name@okaxis).';
      }
    }
    return null;
  }

  void proceedToPayment() {
    final error = validateForm();
    if (error != null) {
      errorMessage.value = error;
      return;
    }

    final paise = parsedAmountPaise!;
    Get.toNamed(
      AppRoutes.paymentPending,
      arguments: {
        'amountPaise': paise,
        'method': method.value,
        'detail': method.value == FundPaymentMethod.upi
            ? '${selectedUpiApp.value} (${upiIdController.text.trim()})'
            : 'Card (${cardNumberController.text.trim()})',
      },
    );
  }

  /// Demo bypass allowing evaluators to credit the exact requested amount immediately.
  Future<void> bypassAndAddDemoFunds(int amountPaise) async {
    if (isProcessing.value) return;
    isProcessing.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await portfolio.topUpDemoWallet(amountPaise: amountPaise);
    isProcessing.value = false;

    // Pop PaymentPending + AddFunds back to Orders/Profile screen.
    Get.until(
      (route) => route.settings.name == AppRoutes.home || route.isFirst,
    );
    Get.snackbar(
      'Demo Funds Added',
      '${Money.format(amountPaise)} credited via demo bypass.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.forestDark,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
    );
  }
}
