import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/usuario_registro.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<void> registrar(UsuarioRegistro usuario) async {
    final url = Uri.parse("${ApiConfig.baseUrl}/api/usuarios/registro");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(usuario.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception(ApiConfig.obtenerMensajeError(response));
    }
  }

  Future<LoginResponse> login(LoginRequest request) async {
    final url = Uri.parse("${ApiConfig.baseUrl}/api/auth/login");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
      ApiConfig.token = loginResponse.token;
      ApiConfig.isAdmin = loginResponse.isAdmin;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', loginResponse.token);
      await prefs.setBool('isAdmin', loginResponse.isAdmin);
      await prefs.setString('expiracion', loginResponse.expiracion);

      return loginResponse;
    }

    throw Exception(ApiConfig.obtenerMensajeError(response));
  }

  Future<bool> checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final isAdmin = prefs.getBool('isAdmin') ?? false;
    final expiracionStr = prefs.getString('expiracion');

    if (token != null && token.isNotEmpty && expiracionStr != null) {
      final expiracionDate = DateTime.tryParse(expiracionStr);
      if (expiracionDate != null && DateTime.now().isBefore(expiracionDate)) {
        ApiConfig.token = token;
        ApiConfig.isAdmin = isAdmin;
        return true;
      }
    }
    await logout();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('isAdmin');
    await prefs.remove('expiracion');
    ApiConfig.token = "";
    ApiConfig.isAdmin = false;
  }
}
