import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/order_model.dart';

/// Controls top-level bottom navigation and quick cross-tab navigation.
class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void selectTab(int index) {
    currentIndex.value = index;
  }

  void openTradeTicket(String symbol, {OrderSide initialSide = OrderSide.buy}) {
    Get.toNamed(
      AppRoutes.tradeTicket,
      arguments: {'symbol': symbol, 'side': initialSide},
    );
  }
}
