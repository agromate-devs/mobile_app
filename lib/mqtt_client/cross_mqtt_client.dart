import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';

import './mqtt_client_native_helper.dart'
    if (dart.library.js) 'mqtt_client_web_helper.dart';

// Cross-platform implementation of MqttClient
// The platform-specific function can't be put in the same class since they make failing the compilation
class CrossMqttClient {
  /// Create an MqttClient based on the platform
  static MqttClient createMqttClient(String broker, String clientId) {
    final helper = MqttClientImplementation();

    if (kIsWeb) {
      var client = helper.createWebClient(broker, clientId);
      if (client == null) {
        throw Exception("Failed to create MQTT client for web platform.");
      }
      return client;
    } else {
      var client = helper.createNativeClient(broker, clientId);
      if (client == null) {
        throw Exception("Failed to create MQTT client for native platform.");
      }
      return client;
    }
  }

  /// Splits a broker URL like `mqtts://broker.example.com:8883/path` into the
  /// host and port expected by [createMqttClient] and [MqttClient.port].
  ///
  /// If the URL has no port, the default for its scheme is used
  /// (1883 for `mqtt`, 8883 for `mqtts`).
  static ({String host, int port}) parseMqttBrokerUrl(String url) {
    final uri = Uri.parse(url);
    if (uri.host.isEmpty) {
      throw FormatException("Invalid MQTT broker URL", url);
    }
    final port = uri.hasPort ? uri.port : (uri.scheme == "mqtts" ? 8883 : 1883);
    return (host: uri.host, port: port);
  }
}
