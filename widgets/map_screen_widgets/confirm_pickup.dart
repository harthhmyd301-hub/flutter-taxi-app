import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rehla/providers/map_provider.dart';

class ConfirmPickup extends StatefulWidget {
  const ConfirmPickup({super.key});

  @override
  State<ConfirmPickup> createState() => _ConfirmPickupState();
}

class _ConfirmPickupState extends State<ConfirmPickup> {

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapProvider = Provider.of<MapProvider>(context);

    return Column(
      children: [
        // ================= INFO =================
        Text("Device Address: ${mapProvider.deviceAddress}"),
        Text("Remote Address: ${mapProvider.remoteAddress}"),

        Text("Distance: ${mapProvider.distance} km"),
        Text("Cost: ${mapProvider.cost}"),

        const SizedBox(height: 20),

        // ================= CONFIRM BUTTON =================
        ElevatedButton(
          onPressed: () {
            mapProvider.confirmTrip();
            _showSnack("Trip Confirmed");
          },
          child: const Text("Confirm Trip"),
        ),

        // ================= CANCEL BUTTON =================
        ElevatedButton(
          onPressed: () {
            mapProvider.cancelTrip();
            _showSnack("Trip Cancelled");
          },
          child: const Text("Cancel Trip"),
        ),

        // ================= AUTO CANCEL =================
        ElevatedButton(
          onPressed: () {
            mapProvider.triggerAutoCancelTrip();
            _showSnack("Auto Cancel Triggered");
          },
          child: const Text("Auto Cancel"),
        ),
      ],
    );
  }
}