class AppConfig {
  /// URL задеплоенного Cloudflare Worker (без слэша на конце).
  static const String workerBaseUrl = '<subdomain>';
  
  /// Резервный STUN на случай недоступности Worker.
  static const List<Map<String, dynamic>> fallbackIceServers = [
    {
      'urls': [
        'stun:stun.l.google.com:19302',
        'stun:stun1.l.google.com:19302',
      ],
    },
  ];
}