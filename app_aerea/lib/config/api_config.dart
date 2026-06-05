import 'dart:convert';

class ApiConfig {
  // Local Android emulator:
  // static const String baseUrl = "http://localhost:5000";

  // Celular físico en la misma red (o mediante USB Debugging con adb reverse):
  static const String baseUrl = "http://127.0.0.1:5000";

  // Render:
  // static const String baseUrl = "https://tu-api.onrender.com";

  static String token = "";
  static bool isAdmin = false;

  static String obtenerMensajeError(dynamic response) {
    try {
      String body = "";
      if (response is String) {
        body = response;
      } else {
        try {
          body = utf8.decode(response.bodyBytes as List<int>);
        } catch (_) {
          try {
            body = response.body.toString();
          } catch (_) {
            body = response.toString();
          }
        }
      }
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        if (decoded.containsKey('error') && decoded['error'] != null && decoded['error'].toString().isNotEmpty) {
          return decoded['error'].toString();
        }
        if (decoded.containsKey('detalle') && decoded['detalle'] != null && decoded['detalle'].toString().isNotEmpty) {
          return decoded['detalle'].toString();
        }
        if (decoded.containsKey('message') && decoded['message'] != null && decoded['message'].toString().isNotEmpty) {
          return decoded['message'].toString();
        }
      }
    } catch (_) {}
    try {
      final bodyText = response.body.toString();
      if (bodyText.isNotEmpty) return bodyText;
    } catch (_) {}
    return response.toString();
  }
}
