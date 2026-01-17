import 'package:ev_charging_station_finder/controllers/navcontroller.dart';
import 'package:ev_charging_station_finder/screens/booking/booking_history.dart';
import 'package:ev_charging_station_finder/screens/routing/explore_stations.dart';
import 'package:ev_charging_station_finder/screens/auth/profile_screen.dart';
import 'package:ev_charging_station_finder/screens/routing/routeplanner.dart';
import 'package:ev_charging_station_finder/services/route_planner.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../screens/home_screen.dart';

class MainShell extends StatelessWidget {
  MainShell({super.key});

  final navCtrl = Get.put(NavController());

  final pages = [
    HomeScreen(),
    // RoutePlannerMapScreen(),

    ExploreMapScreen(), // no constructor params now
    BookingHistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          backgroundColor: const Color(0xFF020617),
          body: pages[navCtrl.currentIndex.value],
          bottomNavigationBar: Obx(() {
            final current = navCtrl.currentIndex.value;

            return Container(
              height: 78,
              decoration: BoxDecoration(
                color: const Color(0xFF020617),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 14,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    index: 0,
                    current: current,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    label: 'Home',
                    onTap: navCtrl.currentIndex,
                  ),
                  _NavItem(
                    index: 1,
                    current: current,
                    icon: Icons.ev_station_outlined,
                    activeIcon: Icons.map,
                    label: 'Explore',
                    onTap: navCtrl.currentIndex,
                  ),
                  _NavItem(
                    index: 2,
                    current: current,
                    icon: Icons.event_available,
                    activeIcon: Icons.ev_station,
                    label: 'Stations',
                    onTap: navCtrl.currentIndex,
                  ),
                  _NavItem(
                    index: 3,
                    current: current,
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'Profile',
                    onTap: navCtrl.currentIndex,
                  ),
                ],
              ),
            );
          }),
        ));
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final int current;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.index,
    required this.current,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = index == current;

    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 18 : 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF22C55E) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color:
                  isActive ? const Color(0xFF022C22) : const Color(0xFF64748B),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? const Color(0xFF022C22)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
