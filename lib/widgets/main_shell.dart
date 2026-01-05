import 'package:ev_charging_station_finder/controllers/navcontroller.dart';
import 'package:ev_charging_station_finder/screens/booking_history.dart';
import 'package:ev_charging_station_finder/screens/explore_stations.dart';
import 'package:ev_charging_station_finder/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../screens/home_screen.dart';

class MainShell extends StatelessWidget {
  MainShell({super.key});

  final navCtrl = Get.put(NavController());

  final pages = [
    HomeScreen(),
    ExploreMapScreen(), // no constructor params now
    BookingHistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: pages[navCtrl.currentIndex.value],
          bottomNavigationBar: BottomNavigationBar(
            unselectedItemColor: Colors.black,
            selectedItemColor: Colors.green,
            currentIndex: navCtrl.currentIndex.value,
            onTap: (index) {
              navCtrl.currentIndex.value = index;
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.map),
                label: 'Explore',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ));
  }
}
