class AppConfig {
  static const String appName = 'Alochona';
  static const String baseUrl = 'https://alochona.softminal.com';
  static const String apiUrl = '$baseUrl/api';
  static const String socketUrl = baseUrl;

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  // ICE servers for WebRTC
  static const List<Map<String, String>> iceServers = [
    {'urls': 'stun:stun.l.google.com:19302'},
    {'urls': 'stun:stun1.l.google.com:19302'},
  ];
}
