import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/trip_model.dart';
import '../models/user_model.dart' as user;

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> checkIfDriver(String email) async {
    DocumentSnapshot snapshot =
        await _firestore.collection('registeredUsers').doc('drivers').get();

    if (!snapshot.exists) {
      return false;
    }

    Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

    if (kDebugMode) {
      print(data);
    }

    if (data['registeredEmails'] == null) {
      return false;
    } else if ((data['registeredEmails'] as List).contains(email)) {
      return true;
    }

    return false;
  }

  Future<void> storeUser(user.User user) async {
    await _firestore.collection('passengers').doc(user.id).set(user.toMap());
    _firestore.collection('registeredUsers').doc('passengers').set({
      'registeredEmails': FieldValue.arrayUnion([user.email]),
    });
  }

  Future<user.User> getUser(String id) async {
    return user.User.fromJson(
      (await _firestore.collection('passengers').doc(id).get()).data()!,
    );
  }

  Stream<user.User> getDriver$(String driverId) {
    return _firestore.collection('drivers').doc(driverId).snapshots().map(
          (DocumentSnapshot snapshot) => user.User.fromJson(
            snapshot.data() as Map<String, dynamic>,
          ),
        );
  }

  Future<String> startTrip(Trip trip) async {
    String docId = _firestore.collection('trips').doc().id;
    trip.id = docId;
    await _firestore.collection('trips').doc(docId).set(trip.toMap());

    return trip.id!;
  }

  Future<void> updateTrip(Trip trip) async {
    await _firestore.collection('trips').doc(trip.id).update(trip.toMap());
  }

  Future<List<Trip>> getCompletedTrips() async {
    return (await _firestore
            .collection('trips')
            .where(
              'passengerId',
              isEqualTo: FirebaseAuth.instance.currentUser!.uid,
            )
            .where('tripCompleted', isEqualTo: true)
            .get())
        .docs
        .map(
          (QueryDocumentSnapshot snapshot) =>
              Trip.fromJson(snapshot.data() as Map<String, dynamic>),
        )
        .toList();
  }

  Stream<Trip> getTrip$(Trip trip) {
    return _firestore.collection('trips').doc(trip.id).snapshots().map(
          (DocumentSnapshot snapshot) =>
              Trip.fromJson(snapshot.data() as Map<String, dynamic>),
        );
  }

  // ===================== Driver-side methods =====================

  Future<void> storeDriver(user.User driver) async {
    await _firestore.collection('drivers').doc(driver.id).set(driver.toMap());
    await _firestore.collection('registeredUsers').doc('drivers').set({
      'registeredEmails': FieldValue.arrayUnion([driver.email]),
    });
  }

  Future<user.User> getDriverProfile(String id) async {
    return user.User.fromJson(
      (await _firestore.collection('drivers').doc(id).get()).data()!,
    );
  }

  /// Stream of trips that have not been accepted, canceled or completed yet,
  /// i.e. trips a driver could pick up.
  Stream<List<Trip>> getOpenTrips$() {
    return _firestore
        .collection('trips')
        .where('accepted', isEqualTo: false)
        .where('canceled', isEqualTo: false)
        .snapshots()
        .map(
          (QuerySnapshot snapshot) => snapshot.docs
              .map(
                (doc) => Trip.fromJson(doc.data() as Map<String, dynamic>),
              )
              .toList(),
        );
  }

  Future<void> acceptTrip(Trip trip, String driverId) async {
    trip.driverId = driverId;
    trip.accepted = true;
    await _firestore.collection('trips').doc(trip.id).update({
      'driverId': driverId,
      'accepted': true,
    });
  }

  Future<void> updateDriverLocation(
    String driverId,
    double latitude,
    double longitude, [
    double heading = 0.0,
  ]) async {
    await _firestore.collection('drivers').doc(driverId).set({
      'userLatitude': latitude,
      'userLongitude': longitude,
      'heading': heading,
    }, SetOptions(merge: true));
  }
}
