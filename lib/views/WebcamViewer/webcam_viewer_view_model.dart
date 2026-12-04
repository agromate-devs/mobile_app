import 'dart:convert';

import 'package:agromate/mqtt_client/cross_mqtt_client.dart';
import 'package:agromate/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:uuid/v4.dart';

import 'webcam_viewer_model.dart';
import 'webcam_viewer_repository.dart';

class WebcamViewerViewModel {
  static final _clientID = const UuidV4().generate();

  late final MqttClient _mqttClient;

  // Topics are reserved to the webcam, set in initialize()
  late final String _mainTopic;
  late final String _viewerTopic;
  final _model = WebcamViewerModel();
  final _repository = WebcamViewerRepository();
  RTCPeerConnection? _peerConnection;

  void _mqttListener(List<MqttReceivedMessage<MqttMessage?>>? c) async {
    final message = c![0].payload as MqttPublishMessage;
    final payload = MqttPublishPayload.bytesToStringAsString(
      message.payload.message,
    );
    final data = jsonDecode(payload);

    if (data["senderId"] == _clientID) {
      // Ignore messages sent by this client
      return;
    }

    if (message.variableHeader!.topicName == _mainTopic) {
      if (data["type"] == "viewer-registered") {
        _mqttClient.unsubscribe(_mainTopic);
        final offer = await _peerConnection!.createOffer();
        await _peerConnection!.setLocalDescription(offer);

        final builder = MqttClientPayloadBuilder();
        builder.addString(
          jsonEncode({
            "type": "offer",
            "senderId": _clientID,
            "sdp": offer.sdp,
          }),
        );
        _mqttClient.publishMessage(
          _viewerTopic,
          MqttQos.atMostOnce,
          builder.payload!,
        );
      }
    }

    if (data["type"] == "answer") {
      await _peerConnection!.setRemoteDescription(
        RTCSessionDescription(data["sdp"], data["type"]),
      );
    } else if (data["type"] == "ice-candidate") {
      final candidate = RTCIceCandidate(
        data["candidate"],
        data["sdpMid"],
        data["sdpMLineIndex"],
      );
      await _peerConnection!.addCandidate(candidate);
    }
  }

  Future<bool> _initMqttClient(
    String username,
    String password,
    BuildContext context,
  ) async {
    final mqttURL = dotenv.env['SIGNALING_SERVER_URL'];
    if (mqttURL == null || mqttURL.isEmpty) {
      throw Exception("SIGNALING_SERVER_URL is not set in .env file");
    }

    if (kIsWeb) {
      String webURL;
      int port;
      if (mqttURL.contains("ws://") || mqttURL.contains("wss://")) {
        final broker = CrossMqttClient.parseMqttBrokerUrl(mqttURL);
        webURL = broker.host;
        port = broker.port;
      } else {
        // Test mode for browser
        debugPrint(
          "Running on web, test mode on using MqttBrowserClient and test.mosquitto.org",
        );
        webURL = "ws://test.mosquitto.org";
        port = 8080;
      }

      _mqttClient = CrossMqttClient.createMqttClient(webURL, _clientID);
      _mqttClient.port = port;
      _mqttClient.websocketProtocols =
          MqttClientConstants.protocolsSingleDefault;
    } else {
      final broker = CrossMqttClient.parseMqttBrokerUrl(mqttURL);
      debugPrint("MQTT broker: ${broker.host}:${broker.port}");
      _mqttClient = CrossMqttClient.createMqttClient(broker.host, _clientID);
      _mqttClient.port = broker.port;
    }

    _mqttClient.logging(on: false);

    // Set MQTT 3.1.1
    _mqttClient.setProtocolV311();

    _mqttClient.keepAlivePeriod = 20;

    if (!kIsWeb) {
      final connMess = MqttConnectMessage()
          .withClientIdentifier(_clientID)
          .startClean() // Clean previous webRTC sessions
          .authenticateAs(username, password);
      _mqttClient.connectionMessage = connMess;
    } else {
      final connMess = MqttConnectMessage()
          .withClientIdentifier(_clientID)
          .startClean();
      _mqttClient.connectionMessage = connMess;
    }

    try {
      await _mqttClient.connect();
    } on Exception catch (e) {
      debugPrint("MQTT client exception - $e");
      _mqttClient.disconnect();
      if (!context.mounted) return false;
      showAlert(
        context,
        title: "Can't connect to webcam",
        message: "Failed to connect to signaling server.",
        cancelText: "",
        onProceed: () {
          Navigator.of(context).pop();
        },
        onCancel: () {
          Navigator.of(context).pop();
        },
      );
      return false;
    }

    _mqttClient.subscribe(_mainTopic, MqttQos.atMostOnce);
    _mqttClient.subscribe(_viewerTopic, MqttQos.atMostOnce);

    _mqttClient.updates!.listen(_mqttListener);
    return true;
  }

  Future<void> _initPeerConnection(
    RTCVideoRenderer renderer,
    VoidCallback onIceConnected,
  ) async {
    final iceServers = <Map<String, dynamic>>[
      {'urls': 'stun:stun.l.google.com:19302'},
    ];

    // Fetch TURN credentials from the server
    final turnData = await _repository.getTurnCredentials();
    if (turnData != null) {
      final turnServer = <String, dynamic>{
        'urls': turnData['urls'],
        'username': turnData['username'],
        'credential': turnData['password'],
      };
      iceServers.add(turnServer);
      debugPrint('TURN server configured: ${turnData['urls']}');
    } else {
      debugPrint('No TURN credentials available, using STUN only');
    }

    _peerConnection = await createPeerConnection({'iceServers': iceServers});
    _peerConnection!.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
    );

    _peerConnection!.onTrack = (event) async {
      if (event.streams.isNotEmpty) {
        renderer.srcObject = event.streams[0];
      } else {
        renderer.srcObject ??= await createLocalMediaStream("webcam_stream");
        renderer.srcObject!.addTrack(event.track);
      }
    };

    if (kDebugMode) {
      _peerConnection!.onIceConnectionState = (state) {
        if (state.toString() ==
            "RTCIceConnectionState.RTCIceConnectionStateCompleted") {
          onIceConnected();
        }
        debugPrint("ICE connection state changed: $state");
      };
    }
  }

  Future<void> initialize(
    String webcamID,
    RTCVideoRenderer renderer,
    BuildContext context,
    VoidCallback onIceConnected,
    String username,
    String password,
  ) async {
    _mainTopic = "webrtc/$webcamID/signaling";
    _viewerTopic = "webrtc/$webcamID/$_clientID";
    final mqttConnected = await _initMqttClient(username, password, context);
    if (!mqttConnected) {
      return;
    }
    await _initPeerConnection(renderer, onIceConnected);

    final builder = MqttClientPayloadBuilder();
    builder.addString(
      jsonEncode({
        "type": "register-viewer",
        "target": webcamID,
        "senderId": _clientID,
        "topic": _viewerTopic,
      }),
    );

    if (builder.payload == null) {
      if (context.mounted) {
        showAlert(
          context,
          title: "Error",
          message: "Can't start webcam viewer.",
        );
      }
      return;
    }

    _mqttClient.publishMessage(
      _mainTopic,
      MqttQos.atMostOnce,
      builder.payload!,
    );
    await renderer.initialize();
  }

  Future<void> dispose() async {
    _mqttClient.disconnect();
    if (_peerConnection != null) {
      await _peerConnection!.close();
    }
  }

  String get password => _model.password;

  void setPassword(String newPassword) {
    _model.setPassword(newPassword);
  }

  bool get isPasswordVisible => _model.isPasswordVisible;

  bool get hasPasswordInput => _model.hasPasswordInput;

  void togglePasswordVisibility() {
    _model.togglePasswordVisibility();
  }
}
