import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../theme.dart';
import 'map_screen.dart';
import 'trips_screen.dart';
import 'profile_screen.dart';

class PassengerHomeScreen extends StatefulWidget {
  const PassengerHomeScreen({super.key});

  static const String route = '/passenger-home';

  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends State<PassengerHomeScreen> {
  int _selectedCarType = 2;
  int _currentIndex = 0;

  final List<Map<String, String>> _recentTrips = [
    {'name': 'مستشفى الطارمية', 'address': 'الطارمية - شارع بغداد'},
    {'name': 'جامعة الطارمية', 'address': 'الطارمية - شارع الجامعة'},
    {'name': 'مجمع الطارمية التجاري', 'address': 'الطارمية - شارع 60'},
  ];

  final List<Map<String, dynamic>> _carTypes = [
    {
      'name': 'سيارة كبيرة',
      'desc': 'مناسبة للرحلات الطويلة والراحة',
      'passengers': 6,
      'icon': Icons.airport_shuttle,
    },
    {
      'name': 'سيارة باص',
      'desc': 'مناسبة للعائلات والمجموعات',
      'passengers': 12,
      'icon': Icons.directions_bus,
    },
    {
      'name': 'سيارة صغيرة',
      'desc': 'مناسبة للمشاوير اليومية',
      'passengers': 4,
      'icon': Icons.local_taxi,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).loggedUser;

    return Scaffold(
      backgroundColor: kLightGrey,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== HEADER =====
              Container(
                color: kWhite,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: kYellowLight,
                      child: Icon(Icons.person, color: kYellow, size: 26),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.username ?? 'مرحباً',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(color: kGrey, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.notifications_outlined, size: 26),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ===== BANNER =====
              Container(
                margin: const EdgeInsets.all(16),
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/banner.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'اختر نوع السيارة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 10),

              // ===== CAR TYPES =====
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _carTypes.length,
                  itemBuilder: (context, index) {
                    final car = _carTypes[index];
                    final isSelected = _selectedCarType == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCarType = index;
                        });
                      },
                      child: Container(
                        width: 160,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? kYellowLight : kWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? kYellow : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(car['icon'], color: kYellow),
                            const SizedBox(height: 5),
                            Text(
                              car['name'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${car['passengers']} ركاب',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, MapScreen.route);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: kYellow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text(
                    'طلب رحلة الآن',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: kBlack,
                    ),
                  ),
                ),
              ),
            ),
          ),

          BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });

              if (index == 1) {
                Navigator.pushNamed(context, MapScreen.route);
              } else if (index == 2) {
                Navigator.pushNamed(context, TripsScreen.route);
              } else if (index == 4) {
                Navigator.pushNamed(context, ProfileScreen.route);
              }
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
              BottomNavigationBarItem(icon: Icon(Icons.map), label: 'الخريطة'),
              BottomNavigationBarItem(icon: Icon(Icons.history), label: 'الرحلات'),
              BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'الأرباح'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب'),
            ],
          ),
        ],
      ),
    );
  }
}