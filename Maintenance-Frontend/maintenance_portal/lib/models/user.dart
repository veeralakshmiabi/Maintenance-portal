import 'package:flutter/foundation.dart';

class User {
  final String employeeId;
  final String? name;

  User({required this.employeeId, this.name});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      employeeId: json['main_engineer'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class UserProvider extends ChangeNotifier {
  User? _user;
  String? _selectedPlant;

  User? get user => _user;
  String? get selectedPlant => _selectedPlant;

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    _selectedPlant = null;
    notifyListeners();
  }

  void setSelectedPlant(String plant) {
    _selectedPlant = plant;
    notifyListeners();
  }

  bool get isLoggedIn => _user != null;
}