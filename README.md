# Agromate mobile app

The mobile app of [Agromate](https://agromate-devs.github.io/website/), the open source smart greenhouse. It's the only
way to pair an [Agrosmart](https://github.com/agromate-devs/agrosmart), choose what it grows and control it remotely.

Built with **Flutter** and **MobX**, for Android and iOS. It talks to the
[Agromate server](https://github.com/agromate-devs/server) over REST.

📖 **Documentation:** <https://agromate-devs.github.io/website/docs>

## Features

- **Home**: your Agrosmarts with their latest readings and charts of the sensor history.
- **Pairing**: sends Wi-Fi credentials and MQTT broker to a new Agrosmart with ESP-Touch, then assigns it a plant.
- **Plant care settings**: irrigation and humidification (threshold or time based), water quantity, temperature range,
  grow light intensity, color and schedule, plus manual watering and humidification.
- **Plant catalog**: browse, add and edit plants, with a link to each plant's care guide in the docs.
- **Webcams**: live view of the webcams watching your plants over WebRTC.
- **Wishlist**, **profile** and push **notifications** (low water tank, temperature out of range).

A tour of the screens is in [App overview](https://agromate-devs.github.io/website/docs?article=overview).

## Getting started

Requirements: the [Flutter SDK](https://docs.flutter.dev/get-started/install) (check it with `flutter doctor`), Android
Studio or the Android SDK for Android, Xcode and CocoaPods for iOS, and a running Agromate server.

```bash
git clone https://github.com/agromate-devs/new_mobile_app.git
cd new_mobile_app
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates the MobX *.g.dart files
flutter run
```

> [!NOTE]
> Pairing uses ESP-Touch, so it only works on a **real device** connected to the Wi-Fi network the Agrosmart will use.

The complete guide, including release builds and troubleshooting, is
[Building the app](https://agromate-devs.github.io/website/docs?article=building).

### Configuration

The app reads its configuration from the `.env` file in the project root. It's bundled as an asset (see `pubspec.yaml`),
so the values are fixed at build time: rebuild the app after changing them.

| Variable               | Example                    | Description                                                                          |
| ---------------------- | -------------------------- | ------------------------------------------------------------------------------------ |
| `API_URL`              | `http://192.168.1.10:3000` | Base URL of the server REST API, without trailing slash                              |
| `MQTT_URL`             | `mqtt://192.168.1.10:1883` | MQTT broker sent to the Agrosmart during pairing: it must be reachable by the device |
| `SIGNALING_SERVER_URL` | `mqtt://192.168.1.10:1883` | MQTT broker used by the webcam viewer for the WebRTC signaling                       |

```env
API_URL=http://192.168.1.10:3000
# Must be reachable by Agrosmart
MQTT_URL=mqtt://192.168.1.10:1883
# The signaling server used by webcam viewer
SIGNALING_SERVER_URL=mqtt://192.168.1.10:1883
```

### Firebase

Push notifications use Firebase Cloud Messaging. To use your own Firebase project, regenerate
`lib/firebase_options.dart` and `android/app/google-services.json` with `flutterfire configure`, as described in
[Push notifications](https://agromate-devs.github.io/website/docs?article=push_notifications). The app can also be
built [without notifications](https://agromate-devs.github.io/website/docs?article=building#building-without-notifications).

## Building

```bash
flutter build apk --release   # Android APK
flutter build appbundle       # Android App Bundle
flutter build ipa             # iOS, requires an Apple signing team
```

## Project structure

```text
lib/
├── main.dart
├── views/
│   └── <Screen>/
│       ├── <screen>_view.dart         # widgets
│       ├── <screen>_view_model.dart   # state and logic
│       ├── <screen>_repository.dart   # calls to the server
│       ├── <screen>_model.dart        # MobX store (generates *.g.dart)
│       └── widgets/                   # widgets used only by this screen
├── widgets/               # widgets shared between screens
├── models/                # data classes (Plant, OwnedAgrosmart, Webcam, ...)
├── mqtt_client/           # MQTT client, native and web implementations
└── utils/                 # authenticated HTTP client, base repository, validation, dialogs
test/                      # tests, same layout as lib/
```

## Checks

```bash
dart format lib test
flutter analyze
flutter test
```

## Contributing

Bug reports, ideas and pull requests are welcome. Read
[Contributing to the code](https://agromate-devs.github.io/website/docs?article=contributing_code) before opening a pull
request.
