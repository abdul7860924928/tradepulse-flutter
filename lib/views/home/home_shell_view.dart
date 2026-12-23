import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../controllers/home_controller.dart';
import '../holdings/holdings_view.dart';
import '../market/live_market_view.dart';
import '../orders/orders_profile_view.dart';
import '../watchlist/watchlist_view.dart';


class HomeShellView extends StatelessWidget {
  const HomeShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();

    const pages = [
      LiveMarketView(),
      WatchlistView(),
      HoldingsView(),
      OrdersProfileView(),
    ];

    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(index: home.currentIndex.value, children: pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [
              BoxShadow(
                color: AppColors.forestDark.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: NavigationBar(
              height: 66,
              elevation: 0,
              backgroundColor: Colors.transparent,
              indicatorColor: AppColors.mintSoft,
              selectedIndex: home.currentIndex.value,
              onDestinationSelected: home.selectTab,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.candlestick_chart_outlined),
                  selectedIcon: Icon(
                    Icons.candlestick_chart_rounded,
                    color: AppColors.emeraldDeep,
                  ),
                  label: 'Markets',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmark_border_rounded),
                  selectedIcon: Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.emeraldDeep,
                  ),
                  label: 'Watchlist',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: AppColors.emeraldDeep,
                  ),
                  label: 'Holdings',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.emeraldDeep,
                  ),
                  label: 'Orders',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
