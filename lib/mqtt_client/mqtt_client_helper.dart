import 'package:mqtt_client/mqtt_client.dart';

abstract interface class MqttClientHelper {
  MqttClient? createNativeClient(String broker, String clientId);

  MqttClient? createWebClient(String broker, String clientId);
}
