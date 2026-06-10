import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_utils.dart';

class PrefsService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p {
    assert(_prefs != null, 'PrefsService.init() not called');
    return _prefs!;
  }

  // ── Auth ───────────────────────────────────────────────────────────────────
  static Future<void> saveSession({
    required String uid,
    required String name,
    required String email,
    required String dept,
    required String year,
    required String role,
    String? photo,
    String rollNumber = '',
  }) async {
    await _p.setBool(AppConstants.prefIsLoggedIn, true);
    await _p.setString(AppConstants.prefUserId, uid);
    await _p.setString(AppConstants.prefUserName, name);
    await _p.setString(AppConstants.prefUserEmail, email);
    await _p.setString(AppConstants.prefUserDept, dept);
    await _p.setString(AppConstants.prefUserYear, year);
    await _p.setString(AppConstants.prefUserRole, role);
    await _p.setString(AppConstants.prefUserRollNumber, rollNumber);
    if (photo != null) await _p.setString(AppConstants.prefUserPhoto, photo);
  }

  static Future<void> clearSession() async => _p.clear();

  static bool get isLoggedIn =>
      _p.getBool(AppConstants.prefIsLoggedIn) ?? false;
  static String get uid => _p.getString(AppConstants.prefUserId) ?? '';
  static String get name => _p.getString(AppConstants.prefUserName) ?? '';
  static String get email => _p.getString(AppConstants.prefUserEmail) ?? '';
  static String get dept => _p.getString(AppConstants.prefUserDept) ?? '';
  static String get year => _p.getString(AppConstants.prefUserYear) ?? '';
  static String get role =>
      _p.getString(AppConstants.prefUserRole) ?? 'student';
  static String get photo => _p.getString(AppConstants.prefUserPhoto) ?? '';
  static String get rollNumber =>
      _p.getString(AppConstants.prefUserRollNumber) ?? '';

  // ── Theme ──────────────────────────────────────────────────────────────────
  static bool get isDarkMode =>
      _p.getBool(AppConstants.prefDarkMode) ?? true;
  static Future<void> setDarkMode(bool v) =>
      _p.setBool(AppConstants.prefDarkMode, v);
}
