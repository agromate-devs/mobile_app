import 'package:agromate/models/webcam.dart';
import 'package:mobx/mobx.dart';

part 'webcam_model.g.dart';

class WebcamModel = _WebcamModel with _$WebcamModel;

abstract class _WebcamModel with Store {
  /// Same regex used by agromate_server on POST /webcam.
  static final RegExp _webcamIdRegex = RegExp(r'^cam_[a-z0-9]{8}$');

  @observable
  List<Webcam> webcams = <Webcam>[];

  @action
  void setWebcams(List<Webcam> newWebcams) {
    webcams = newWebcams;
  }

  @action
  void addWebcam(Webcam webcam) {
    webcams = [...webcams, webcam];
  }

  @action
  void removeWebcam(Webcam webcam) {
    webcams = webcams.where((item) => item.id != webcam.id).toList();
  }

  @action
  void clearWebcams() {
    webcams = <Webcam>[];
  }

  /// Returns true if [id] is a valid webcam ID(cam_*).
  bool isValidWebcamId(String id) => _webcamIdRegex.hasMatch(id);
}
