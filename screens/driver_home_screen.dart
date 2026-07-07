import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/trip_model.dart';
import '../providers/driver_provider.dart';
import '../providers/user_provider.dart';
import '../theme.dart';
import 'driver_login_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({Key? key}) : super(key: key);
  static const String route = '/driver-home';

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  bool _isOnline = true;
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DriverProvider>(context, listen: false).initialize();
    });
  }

  void _logout() {
    FirebaseAuth.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DriverLoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context, listen: false).loggedUser;

    return Consumer<DriverProvider>(
      builder: (context, driverProvider, _) {
        return Scaffold(
          backgroundColor: kLightGrey,
          body: SafeArea(
            child: Column(
              children: [
                // ===== Header =====
                Container(
                  color: kWhite,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: kYellowLight,
                        child: const Icon(Icons.person,
                            color: kYellow, size: 26),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.username ?? 'السائق',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _isOnline ? kGreen : kGrey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _isOnline ? 'متصل • سائق' : 'غير متصل',
                                  style: TextStyle(
                                    color: _isOnline ? kGreen : kGrey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: kYellowLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.star, color: kYellow, size: 14),
                            SizedBox(width: 4),
                            Text('4.9',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                            SizedBox(width: 4),
                            Text('التقييم',
                                style:
                                    TextStyle(color: kGrey, fontSize: 10)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Stack(
                        children: [
                          const Icon(Icons.notifications_outlined, size: 26),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                  color: kRed, shape: BoxShape.circle),
                              child: const Center(
                                child: Text('3',
                                    style: TextStyle(
                                        color: kWhite,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _logout,
                        child: const Icon(Icons.menu, size: 26),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // ===== البنر =====
                        Container(
                          margin: const EdgeInsets.all(16),
                          height: 175,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            image: const DecorationImage(
                              image: AssetImage('assets/images/banner.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 0,
                                left: 0,
                                child: Row(
                                  children: List.generate(
                                    8,
                                    (i) => Container(
                                      width: 18,
                                      height: 18,
                                      color: i.isEven
                                          ? kBlack
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: const [
                                      Icon(Icons.location_on,
                                          color: kBlack, size: 18),
                                      Text('تكسي',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                    ]),
                                    const Text('رحلة',
                                        style: TextStyle(
                                            fontSize: 34,
                                            fontWeight: FontWeight.w900,
                                            height: 1.1)),
                                    const Text('—— رحلتك... راحتنا ——',
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                              const Positioned(
                                right: 10,
                                bottom: 16,
                                child: Icon(Icons.local_taxi,
                                    size: 70, color: kBlack),
                              ),
                            ],
                          ),
                        ),

                        // ===== إحصائيات + الحالة =====
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              // حالة الاتصال
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: kWhite,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('أنت الآن',
                                          style: TextStyle(
                                              color: kGrey, fontSize: 11)),
                                      const SizedBox(height: 4),
                                      Text(
                                        _isOnline ? 'متصل' : 'غير متصل',
                                        style: TextStyle(
                                          color: _isOnline ? kGreen : kGrey,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      GestureDetector(
                                        onTap: () => setState(
                                            () => _isOnline = !_isOnline),
                                        child: Container(
                                          width: 50,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            color: _isOnline
                                                ? kGreen
                                                : Colors.grey[300],
                                            borderRadius:
                                                BorderRadius.circular(13),
                                          ),
                                          child: AnimatedAlign(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            alignment: _isOnline
                                                ? Alignment.centerRight
                                                : Alignment.centerLeft,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              margin: const EdgeInsets.all(2),
                                              decoration: const BoxDecoration(
                                                color: kWhite,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'ستصلك الرحلات الجديدة تلقائياً',
                                        style: TextStyle(
                                            color: kGrey, fontSize: 9),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // إحصائيات اليوم
                              Expanded(
                                flex: 2,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: kWhite,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('إحصائيات اليوم',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12)),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _buildStat('💰', 'الأرباح',
                                              '127,500\nد.ع'),
                                          _buildStat(
                                              '🚕', 'الرحلات', '12'),
                                          _buildStat(
                                              '⏱️', 'الوقت', '07:45\nساعة'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // ===== المحفظة =====
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: kWhite,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.account_balance_wallet,
                                    color: kYellow, size: 28),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text('المحفظة',
                                        style: TextStyle(
                                            color: kGrey, fontSize: 11)),
                                    Text('250,000 د.ع',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18)),
                                  ],
                                ),
                                const Spacer(),
                                OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: kYellow),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                  ),
                                  child: const Text('عرض التفاصيل',
                                      style: TextStyle(
                                          fontSize: 11, color: kBlack)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // ===== الخريطة + الطلبات =====
                        if (driverProvider.cameraTarget != null)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // الخريطة
                                Expanded(
                                  child: Container(
                                    height: 260,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.08),
                                            blurRadius: 8),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Stack(
                                        children: [
                                          FlutterMap(
                                            mapController:
                                                driverProvider.controller,
                                            options: MapOptions(
                                              initialCenter:
                                                  driverProvider.cameraTarget!,
                                              initialZoom: 14,
                                            ),
                                            children: [
                                              TileLayer(
                                                urlTemplate:
                                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                                userAgentPackageName:
                                                    'com.rehla.app',
                                              ),
                                              MarkerLayer(
                                                  markers:
                                                      driverProvider.markers),
                                            ],
                                          ),
                                          // طلب جديد overlay
                                          if (driverProvider.openTrips.isNotEmpty)
                                            Positioned(
                                              bottom: 0,
                                              left: 0,
                                              right: 0,
                                              child: _buildTripRequest(
                                                driverProvider.openTrips.first,
                                                driverProvider,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // طلب نشط
                        if (driverProvider.activeTrip != null)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: _buildActiveTrip(
                                driverProvider.activeTrip!, driverProvider),
                          ),

                        const SizedBox(height: 20),

                        // ===== اختصارات سريعة =====
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('اختصارات سريعة',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildShortcut(
                                        Icons.star_outline, 'الوجهات\nالمفضلة'),
                                    _buildShortcut(Icons.account_balance_wallet_outlined,
                                        'الأرباح'),
                                    _buildShortcut(
                                        Icons.people_outline, 'تقييم\nالركاب'),
                                    _buildShortcut(
                                        Icons.headset_mic_outlined, 'المساعدة'),
                                    _buildShortcut(
                                        Icons.notifications_outlined,
                                        'إشعارات'),
                                    _buildShortcut(
                                        Icons.local_taxi_outlined,
                                        'طلبات\nالرحلات'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentTab,
            onTap: (i) => setState(() => _currentTab = i),
            items: [
              const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline), label: 'الحساب'),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  label: 'الأرباح'),
              BottomNavigationBarItem(
                icon: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                      color: kYellow, shape: BoxShape.circle),
                  child: const Icon(Icons.drive_eta, color: kBlack, size: 26),
                ),
                label: 'الرئيسية',
              ),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.history), label: 'الرحلات'),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.map_outlined), label: 'الخريطة'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStat(String emoji, String label, String value) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            textAlign: TextAlign.center),
        Text(label,
            style: const TextStyle(color: kGrey, fontSize: 9),
            textAlign: TextAlign.center),
      ],
    );
  }

  Widget _buildShortcut(IconData icon, String label) {
    return Container(
      width: 70,
      margin: const EdgeInsets.only(right: 10),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: kWhite,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06), blurRadius: 6),
              ],
            ),
            child: Icon(icon, color: kYellow, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(fontSize: 9, color: kGrey),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildTripRequest(Trip trip, DriverProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: kYellow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('طلب جديد',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              ),
              const Spacer(),
              Text('${trip.distance?.toStringAsFixed(1) ?? '?'} كم',
                  style: const TextStyle(fontSize: 11)),
              const Icon(Icons.chevron_right, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const CircleAvatar(radius: 5, backgroundColor: kGreen),
              const SizedBox(width: 6),
              Expanded(
                child: Text(trip.pickupAddress ?? 'نقطة الالتقاط',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const CircleAvatar(radius: 5, backgroundColor: kRed),
              const SizedBox(width: 6),
              Expanded(
                child: Text(trip.destinationAddress ?? 'الوجهة',
                    style: const TextStyle(fontSize: 11),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'التعرفة التقديرية: ${trip.cost?.toStringAsFixed(0) ?? '?'} د.ع',
                style: const TextStyle(fontSize: 10, color: kGrey),
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  side: const BorderSide(color: kYellow),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('تجاهل',
                    style: TextStyle(fontSize: 10, color: kBlack)),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: () => provider.acceptTrip(trip),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('قبول الطلب',
                    style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTrip(Trip trip, DriverProvider provider) {
    String stage;
    String nextLabel;
    VoidCallback? nextAction;

    if (trip.tripCompleted == true) {
      stage = 'اكتملت الرحلة';
      nextLabel = '';
      nextAction = null;
    } else if (trip.reachedDestination == true) {
      stage = 'وصلت للوجهة';
      nextLabel = 'إنهاء الرحلة';
      nextAction = provider.completeTrip;
    } else if (trip.started == true) {
      stage = 'الرحلة جارية';
      nextLabel = 'وصلت للوجهة';
      nextAction = provider.markReachedDestination;
    } else if (trip.arrived == true) {
      stage = 'بانتظار الراكب';
      nextLabel = 'بدء الرحلة';
      nextAction = provider.startTrip;
    } else {
      stage = 'في الطريق لنقطة الالتقاط';
      nextLabel = 'وصلت لنقطة الالتقاط';
      nextAction = provider.markArrived;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kYellow, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(stage,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Text('من: ${trip.pickupAddress ?? '-'}',
              style: const TextStyle(fontSize: 12, color: kGrey)),
          Text('إلى: ${trip.destinationAddress ?? '-'}',
              style: const TextStyle(fontSize: 12, color: kGrey)),
          const SizedBox(height: 12),
          if (nextAction != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: nextAction,
                child: Text(nextLabel),
              ),
            ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: provider.cancelActiveTrip,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kRed),
                foregroundColor: kRed,
              ),
              child: const Text('إلغاء الرحلة'),
            ),
          ),
        ],
      ),
    );
  }
}
