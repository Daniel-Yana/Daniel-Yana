import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<User?> login(String username, String password) async {
    try {
      final user = await _db.getUser(username, password);
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(AppConstants.prefUserId, user.id!);
        await prefs.setString(AppConstants.prefUsername, user.username);
      }
      return user;
    } catch (e) {
      return null;
    }
  }

  Future<bool> register(User user) async {
    try {
      if (await _db.userExists(user.username)) {
        return false;
      }
      final id = await _db.insertUser(user);
      return id > 0;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefUserId);
    await prefs.remove(AppConstants.prefUsername);
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(AppConstants.prefUserId);
    if (userId != null) {
      return await _db.getUserById(userId);
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(AppConstants.prefUserId) != null;
  }
}
