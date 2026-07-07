import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rehla/providers/map_provider.dart';

class SearchDriver extends StatefulWidget {
  const SearchDriver({super.key});

  @override
  State<SearchDriver> createState() => _SearchDriverState();
}

class _SearchDriverState extends State<SearchDriver> {
  @override
  Widget build(BuildContext context) {
    final mapProvider = Provider.of<MapProvider>(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ================= STATUS =================
        Text(
          mapProvider.mapAction == "confirmed"
              ? "Searching for driver..."
              : "Waiting for trip confirmation",
          style: const TextStyle(fontSize: 18),
        ),

        const SizedBox(height: 20),

        // ================= INFO =================
        Text("Distance: ${mapProvider.distance} km"),
        Text("Cost: ${mapProvider.cost}"),

        const SizedBox(height: 20),

        // ================= CANCEL BUTTON =================
        ElevatedButton(
          onPressed: () {
            mapProvider.cancelTrip();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Trip Cancelled")),
            );
          },
          child: const Text("Cancel Search"),
        ),
      ],
    );
  }
}