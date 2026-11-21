import 'package:agromate/mqtt_client/mqtt_client_helper.dart';
import 'package:mqtt_client/mqtt_browser_client.dart'; // Gives compilation error on native platforms, so we need to use conditional imports
import 'package:mqtt_client/mqtt_client.dart';

class MqttClientImplementation implements MqttClientHelper {
  @override
  MqttClient? createNativeClient(String broker, String clientId) {
    return null;
  }

  @override
  MqttClient? createWebClient(String broker, String clientId) {
    return MqttBrowserClient(broker, clientId);
  }
}
