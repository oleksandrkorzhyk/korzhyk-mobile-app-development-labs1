import 'dart:convert';

import 'package:flutter_application_1/domain/models/user_model.dart';
import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthRepository implements IAuthRepository {
  static const String _usersKey = 'smart_home_users';
  static const String _currentUserKey = 'smart_home_current_user';

  @override
  Future<bool> register(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _readUsers(prefs);
    final exists = users.any(
      (u) => u.email.toLowerCase() == user.email.toLowerCase(),
    );
    if (exists) return false;

    users.add(user);
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    return true;
  }

  @override
  Future<UserModel?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _readUsers(prefs);
    try {
      final user = users.firstWhere(
        (u) =>
            u.email.toLowerCase() == email.toLowerCase() &&
            u.password == password,
      );
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
      return user;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_currentUserKey);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  List<UserModel> _readUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
