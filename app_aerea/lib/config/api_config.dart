class ApiConfig {
  // Local Android emulator:
  // static const String baseUrl = "http://localhost:5000";

  // Celular físico en la misma red (o mediante USB Debugging con adb reverse):
  static const String baseUrl = "http://127.0.0.1:5000";

  // Render:
  // static const String baseUrl = "https://tu-api.onrender.com";

  static String token = "";
  static bool isAdmin = false;
}
