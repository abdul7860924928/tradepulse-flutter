import 'package:get/get.dart';

import '../../controllers/add_funds_controller.dart';
import '../../controllers/trade_ticket_controller.dart';
import '../../views/auth/login_view.dart';
import '../../views/auth/register_view.dart';
import '../../views/auth/splash_view.dart';
import '../../views/home/home_shell_view.dart';
import '../../views/orders/add_funds_view.dart';
import '../../views/orders/payment_pending_view.dart';
import '../../views/trade/order_confirmation_view.dart';
import '../../views/trade/trade_ticket_view.dart';
import 'app_routes.dart';

/// Centralized GetX route table.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeShellView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.tradeTicket,
      page: () => const TradeTicketView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TradeTicketController>(() => TradeTicketController());
      }),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.orderConfirmation,
      page: () => const OrderConfirmationView(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.addFunds,
      page: () => const AddFundsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AddFundsController>(() => AddFundsController());
      }),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.paymentPending,
      page: () => const PaymentPendingView(),
      transition: Transition.rightToLeftWithFade,
    ),
  ];
}
