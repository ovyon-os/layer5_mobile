class AppConstants {
  AppConstants._();

  static const String appName = 'OVYON';
  static const String packageName = 'io.ovyonos.companion';
  static const String version = '0.1.0';

  static const int connectTimeout = 10000;
  static const int receiveTimeout = 15000;
  static const int webSocketReconnectDelay = 3000;
  static const int sensorReportInterval = 300;

  static const String defaultScheme = 'https';
  static const int defaultPort = 8123;

  static const List<String> supportedDomains = [
    'light',
    'switch',
    'lock',
    'cover',
    'climate',
    'media_player',
    'sensor',
    'binary_sensor',
    'fan',
    'vacuum',
    'camera',
    'alarm_control_panel',
    'scene',
    'automation',
    'input_boolean',
    'input_number',
    'input_select',
    'input_text',
    'input_datetime',
    'number',
    'text',
    'select',
    'button',
    'event',
    'update',
    'valve',
    'water_heater',
    'siren',
    'humidifier',
    'lawn_mower',
    'lock',
    'notify',
    'remote',
    'siren',
    'stt',
    'tts',
    'todo',
    'weather',
  ];
}
