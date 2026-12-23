import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/market_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../controllers/watchlist_controller.dart';


class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<HomeController>(HomeController(), permanent: true);
    Get.put<MarketController>(MarketController(), permanent: true);
    Get.put<WatchlistController>(WatchlistController(), permanent: true);
    Get.put<PortfolioController>(PortfolioController(), permanent: true);
  }
}
