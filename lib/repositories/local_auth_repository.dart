import 'dart:convert';

import 'package:foda/models/user.dart';
import 'package:foda/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local persistent credential store backed by [SharedPreferences].
///
/// Coursework note: passcodes are stored as plain text inside
/// [SharedPreferences] for simplicity; production apps should store salted
/// password hashes or use platform secure storage / a remote auth backend.
class LocalAuthRepository implements AuthRepository {
  static const String _usersKey = 'foda_registered_users';
  static const String _activeUserKey = 'foda_active_user';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<bool> hasRegisteredUsers() async {
    final records = await _loadRecords();
    return records.isNotEmpty;
  }

  @override
  Future<User?> getSavedUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_activeUserKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      return User.fromJson(raw);
    } catch (_) {
      await prefs.remove(_activeUserKey);
      return null;
    }
  }

  @override
  Future<User> register({
    required String name,
    required String passcode,
    bool rememberSession = true,
  }) async {
    final trimmedName = name.trim();
    final normalizedName = trimmedName.toLowerCase();
    final records = await _loadRecords();

    final exists = records.any(
      (record) =>
          (record['name'] as String? ?? '').toLowerCase() == normalizedName,
    );
    if (exists) {
      throw Exception('An account named "$trimmedName" already exists.');
    }

    final slug = normalizedName.replaceAll(RegExp(r'\s+'), '.');
    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      email: '$slug@foda.local',
    );

    records.add({
      ...user.toMap(),
      'passcode': passcode,
    });

    await _saveRecords(records);
    await _persistActiveUser(user, rememberSession: rememberSession);
    return user;
  }

  @override
  Future<User> login({
    required String name,
    required String passcode,
    bool rememberSession = true,
  }) async {
    final trimmedName = name.trim();
    final normalizedName = trimmedName.toLowerCase();
    final records = await _loadRecords();

    Map<String, dynamic>? matchedRecord;
    for (final record in records) {
      final storedName = (record['name'] as String? ?? '').toLowerCase();
      if (storedName == normalizedName) {
        matchedRecord = record;
        break;
      }
    }

    if (matchedRecord == null) {
      throw Exception(
        'No saved account for "$trimmedName". Switch to Create Account first.',
      );
    }

    if (matchedRecord['passcode'] != passcode) {
      throw Exception('Incorrect passcode. Please try again.');
    }

    final user = User.fromMap(matchedRecord);
    await _persistActiveUser(user, rememberSession: rememberSession);
    return user;
  }

  @override
  Future<void> logout() async {
    final prefs = await _prefs;
    await prefs.remove(_activeUserKey);
  }

  Future<List<Map<String, dynamic>>> _loadRecords() async {
    final prefs = await _prefs;
    final rawList = prefs.getString(_usersKey);
    if (rawList == null || rawList.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawList);
      if (decoded is! List) {
        throw const FormatException('Stored account records must be a JSON list.');
      }
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      // Avoid returning an empty list on corruption so new registrations
      // cannot silently overwrite existing saved accounts.
      throw const FormatException(
        'Saved account data is corrupted and could not be read.',
      );
    }
  }

  Future<void> _saveRecords(List<Map<String, dynamic>> records) async {
    final prefs = await _prefs;
    await prefs.setString(_usersKey, jsonEncode(records));
  }

  Future<void> _persistActiveUser(
    User user, {
    required bool rememberSession,
  }) async {
    final prefs = await _prefs;
    if (rememberSession) {
      await prefs.setString(_activeUserKey, user.toJson());
    } else {
      await prefs.remove(_activeUserKey);
    }
  }
}
