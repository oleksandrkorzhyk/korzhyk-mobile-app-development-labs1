import 'package:flutter_application_1/domain/models/user_model.dart';

abstract class IAuthRepository {
  Future<bool> register(UserModel user);
  Future<UserModel?> login(String email, String password);
  Future<UserModel?> getCurrentUser();
  Future<void> logout();
}
