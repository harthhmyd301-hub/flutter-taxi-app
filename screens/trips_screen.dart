import 'package:flutter/material.dart';

import '../models/trip_model.dart';
import '../services/database_service.dart';
import '../theme.dart';
import '../widgets/custom_side_drawer.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({Key? key}) : super(key: key);

  static const String route = '/trips';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      appBar: AppBar(title: const Text('رحلاتي السابقة')),
      drawer: const CustomSideDrawer(),
      body: FutureBuilder(
        future: DatabaseService().getCompletedTrips(),
        builder: (BuildContext context, AsyncSnapshot<List<Trip>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kYellow),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return const Center(
              child: Text(
                'حدث خطأ في تحميل الرحلات',
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          List<Trip> trips = snapshot.data!;

          return trips.isNotEmpty
              ? ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  itemCount: trips.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildTripCard(trips[index]);
                  },
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 80,
                        color: Colors.white12,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'لا توجد رحلات سابقة',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
        },
      ),
    );
  }

  Widget _buildTripCard(Trip trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kDarkGrey,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.circle, color: kYellow, size: 10),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip.pickupAddress ?? 'نقطة الالتقاط',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Container(
                width: 2,
                height: 20,
                color: Colors.white24,
                margin: const EdgeInsets.symmetric(vertical: 2),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.location_on, color: kYellow, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    trip.destinationAddress ?? 'الوجهة',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: Colors.white10),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.straighten, color: Colors.white38, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${trip.distance?.toStringAsFixed(2) ?? '0'} كم',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: kYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '\$${trip.cost?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(
                      color: kBlack,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
