import 'package:foda/models/user.dart';

/// Abstract contract for persisting and verifying local login credentials.
abstract class AuthRepository {
  Future<bool> hasRegisteredUsers();

  Future<User?> getSavedUser();

  Future<User> register({
    required String name,
    required String passcode,
    bool rememberSession = true,
  });

  Future<User> login({
    required String name,
    required String passcode,
    bool rememberSession = true,
  });

  Future<void> logout();
}
