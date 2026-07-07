import 'package:flutter/material.dart';

class RatingScreen extends StatelessWidget {
  final String driverName;
  final double tripCost;
  final String tripId;

  const RatingScreen({
    super.key,
    required this.driverName,
    required this.tripCost,
    required this.tripId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("تقييم الرحلة"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "السائق: $driverName",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              "السعر: $tripCost",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            const Text("قم بتقييم الرحلة"),
          ],
        ),
      ),
    );
  }
}