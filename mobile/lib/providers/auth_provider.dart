import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';

  AppUser? _user;
  String? _token;
  String? _role;
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;
  String? get token => _token;
  String? get role => _role;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isOwner => _role == 'owner';

  Future<bool> tryAutoLogin() async {
    _loading = true;
    notifyListeners();
    try {
      final savedToken = await _storage.read(key: _tokenKey);
      final savedRole = await _storage.read(key: _roleKey);
      if (savedToken == null || savedToken.isEmpty) {
        _loading = false;
        notifyListeners();
        return false;
      }

      _token = savedToken;
      _role = savedRole ?? 'user';
      ApiService.setToken(_token);

      final res = await ApiService.getMe().timeout(const Duration(seconds: 12));
      _role = res['role'] ?? _role;
      _user = AppUser.fromJson(res['user'], roleOverride: _role);
      _loading = false;
      notifyListeners();
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    required String role,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final fcmToken = await NotificationService.getFcmToken();
      final res = await ApiService.login(
        email: email.trim(),
        password: password,
        role: role,
        fcmToken: fcmToken,
      );

      _token = res['token'];
      _role = res['role'] ?? role;
      ApiService.setToken(_token);
      _user = AppUser.fromJson(res['user'], roleOverride: _role);

      await _storage.write(key: _tokenKey, value: _token);
      await _storage.write(key: _roleKey, value: _role);

      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signupUser(Map<String, dynamic> payload) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final fcmToken = await NotificationService.getFcmToken();
      if (fcmToken != null) payload['fcmToken'] = fcmToken;

      final res = await ApiService.signupUser(payload);
      _token = res['token'];
      _role = 'user';
      ApiService.setToken(_token);
      _user = AppUser.fromJson(res['user'], roleOverride: 'user');

      await _storage.write(key: _tokenKey, value: _token);
      await _storage.write(key: _roleKey, value: 'user');

      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signupOwnerWithPg({
    required Map<String, String> fields,
    required List<XFile> photos,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final fcmToken = await NotificationService.getFcmToken();
      if (fcmToken != null) fields['fcmToken'] = fcmToken;

      final res = await ApiService.signupOwnerWithPg(
        fields: fields,
        photos: photos,
      );
      _token = res['token'];
      _role = 'owner';
      ApiService.setToken(_token);
      _user = AppUser.fromJson(res['user'], roleOverride: 'owner');

      await _storage.write(key: _tokenKey, value: _token);
      await _storage.write(key: _roleKey, value: 'owner');

      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> payload) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.updateMe(payload);
      _user = AppUser.fromJson(res['user'], roleOverride: _role);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshMe() async {
    try {
      final res = await ApiService.getMe();
      _user = AppUser.fromJson(res['user'], roleOverride: _role);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _user = null;
    _error = null;
    _loading = false;
    ApiService.setToken(null);
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    notifyListeners();
  }
}
