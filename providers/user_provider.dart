import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  dynamic loggedUser;

  UserProvider();

  void setUser(dynamic user) {
    loggedUser = user;
    notifyListeners();
  }

  void clearUser() {
    loggedUser = null;
    notifyListeners();
  }
}