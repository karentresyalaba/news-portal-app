import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isAuthenticated = false;
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;

  // =======================================================
  // 🔥 FUNGSI KRITIS: MEMERIKSA DAN MEMUAT USER SAAT STARTUP
  // =======================================================
  Future<void> checkAuth() async {
    // 1. Cek token lokal
    _isAuthenticated = await _authService.isLoggedIn();
    
    if (_isAuthenticated) {
      try {
        // 2. Jika token ada, panggil API untuk mendapatkan data user (memvalidasi token di Laravel)
        _user = await _apiService.getUser(); 
      } catch (e) {
        // 3. JIKA GAGAL (Status 401 Unauthorized karena token expired/invalid), 
        // kita hapus token lokal
        await _authService.logout();
        _isAuthenticated = false;
        _user = null;
        if (kDebugMode) {
          print('Token invalid atau kadaluarsa. Otentikasi dibatalkan: $e');
        }
      }
    }
    notifyListeners();
  }

  // =======================================================
  // FUNGSI OTENTIKASI
  // =======================================================

  Future<void> login(String email, String password) async {
    try {
      final response = await _apiService.login(email, password);
      
      // Simpan token ke local storage melalui AuthService
      await _authService.saveToken(response['token']); 
      
      _user = User.fromJson(response['user']);
      _isAuthenticated = true;
      notifyListeners();
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      final response = await _apiService.register(name, email, password);
      
      // Simpan token ke local storage melalui AuthService
      await _authService.saveToken(response['token']); 
      
      _user = User.fromJson(response['user']);
      _isAuthenticated = true;
      notifyListeners();
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      // 1. Kirim request logout ke server Laravel (opsional, tapi disarankan)
      await _apiService.logout(); 
    } catch (e) {
      if (kDebugMode) {
        print('Error saat logout server: $e');
      }
      // Kita tetap lanjutkan logout lokal meskipun server error
    } finally {
      // 2. Hapus token lokal dan reset status
      await _authService.logout();
      _user = null;
      _isAuthenticated = false;
      notifyListeners();
    }
  }
}