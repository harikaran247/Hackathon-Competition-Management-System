import 'package:flutter/material.dart';
import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAdmin => _currentUser?.role == 'admin';

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    _isLoading = false;

    if (email == 'admin@hack.in' && password == 'admin123') {
      _currentUser = UserModel(
        uid: '1',
        name: 'Admin User',
        email: 'admin@hack.in',
        department: 'Administration',
        year: 'Admin',
        role: 'admin',
        photoUrl: null,
        createdAt: DateTime.now(),
      );
      notifyListeners();
      return 'admin';
    } else if (email.isNotEmpty && password.isNotEmpty) {
      _currentUser = UserModel(
        uid: '2',
        name: email.split('@').first.replaceAll('.', ' '),
        email: email,
        department: 'Computer Science',
        year: '1st Year',
        role: 'student',
        photoUrl: null,
        createdAt: DateTime.now(),
      );
      notifyListeners();
      return 'student';
    }
    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
