import 'package:flutter_application_1/domain/repositories/i_auth_repository.dart';
import 'package:flutter_application_1/logic/auth/auth_state.dart';
import 'package:flutter_application_1/services/network_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  final IAuthRepository _authRepo;
  final NetworkService _networkService;

  AuthCubit(this._authRepo, this._networkService) : super(const AuthInitial());

  Future<void> checkSession() async {
    final user = await _authRepo.getCurrentUser();
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(const Unauthenticated());
    }
  }

  Future<void> login(String email, String password) async {
    final online = await _networkService.hasConnection();
    if (!online) {
      emit(
        const AuthError('Немає підключення до інтернету. Вхід заблоковано.'),
      );
      return;
    }
    emit(const AuthLoading());
    final user = await _authRepo.login(email, password);
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(const AuthError('Невірний email або пароль'));
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    emit(const Unauthenticated());
  }
}
