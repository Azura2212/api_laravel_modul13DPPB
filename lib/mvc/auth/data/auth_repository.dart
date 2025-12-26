import 'package:dio/dio.dart';
import '../../../core/dio_client.dart';
import 'user_model.dart';

class AuthRepository {
  final DioClient _client;

  AuthRepository(this._client);

  // --- REGISTER ---
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      final data = response.data ?? {};
      
      return {
        'user': UserModel.fromJson(data['user'] as Map<String, dynamic>),
        'token': data['access_token'] as String,
        'message': data['message'] as String? ?? 'Registration successful',
      };
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal registrasi');
    }
  }

  // --- LOGIN ---
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data ?? {};
      
      return {
        'user': UserModel.fromJson(data['user'] as Map<String, dynamic>),
        'token': data['access_token'] as String,
        'message': data['message'] as String? ?? 'Login berhasil',
      };
    } on DioException catch (e) {
      // Handle error spesifik
      final status = e.response?.statusCode;
      
      if (status == 401) {
        throw Exception('Email atau password salah');
      }
      
      if (status == 422) {
        throw Exception('Input tidak valid. Periksa email dan password.');
      }
      
      // Error lainnya ditangani oleh DioClient atau lempar pesan default
      throw Exception(e.message ?? 'Gagal login. Coba lagi.');
    }
  }

  // --- LOGOUT ---
  Future<String> logout() async {
    try {
      final response = await _client.post<Map<String, dynamic>>('/logout');
      final data = response.data ?? {};
      return data['message'] as String? ?? 'Logout successful';
    } catch (e) {
      throw Exception('Gagal logout: $e');
    }
  }

  // --- GET PROFILE (Untuk Cek Token Valid/Tidak) ---
  Future<UserModel> getProfile() async {
    try {
      // Endpoint /me biasanya digunakan untuk cek user yang sedang login
      final response = await _client.get<Map<String, dynamic>>('/me'); // Pastikan endpoint ini ada di Laravel route api.php
      final data = response.data ?? {};
      
      // Sesuaikan parsing ini dengan respons API Laravel kamu (kadang dibungkus 'data', kadang langsung)
      // Asumsi respons: { "id": 1, "name": "Budi", ... } atau { "user": { ... } }
      if (data.containsKey('user')) {
         return UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }
      return UserModel.fromJson(data);
      
    } catch (e) {
      throw Exception('Gagal memuat profil: $e');
    }
  }
}