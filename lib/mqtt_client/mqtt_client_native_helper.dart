import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import 'mqtt_client_helper.dart';

class MqttClientImplementation implements MqttClientHelper {
  @override
  MqttClient? createNativeClient(String broker, String clientId) {
    return MqttServerClient(broker, clientId);
  }

  @override
  MqttClient? createWebClient(String broker, String clientId) {
    return null;
  }
}
