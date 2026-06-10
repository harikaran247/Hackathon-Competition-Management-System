import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppConstants {
  static const appName = 'HackHub';
  static const appVersion = '1.0.0';

  // SharedPreferences keys
  static const prefIsLoggedIn = 'isLoggedIn';
  static const prefUserId = 'userId';
  static const prefUserName = 'userName';
  static const prefUserEmail = 'userEmail';
  static const prefUserDept = 'userDept';
  static const prefUserYear = 'userYear';
  static const prefUserRole = 'userRole';
  static const prefUserPhoto = 'userPhoto';
  static const prefUserRollNumber = 'userRollNumber';
  static const prefDarkMode = 'darkMode';
}

class AppUtils {
  static String generateCode([int length = 6]) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rng = Random();
    return List.generate(length, (_) => chars[rng.nextInt(chars.length)])
        .join();
  }

  static void showSnack(BuildContext context, String msg,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  static String timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'active':
        return AppColors.success;
      case 'upcoming':
        return AppColors.warning;
      case 'ended':
        return AppColors.textSecondary;
      case 'reviewed':
        return AppColors.success;
      default:
        return AppColors.warning;
    }
  }

  static IconData notifIcon(String type) {
    switch (type) {
      case 'success':
        return Icons.check_circle_rounded;
      case 'warning':
        return Icons.warning_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  static Color notifColor(String type) {
    switch (type) {
      case 'success':
        return AppColors.success;
      case 'warning':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }
}
