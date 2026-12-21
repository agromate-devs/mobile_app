import 'package:mobx/mobx.dart';

part 'webcam_viewer_model.g.dart';

class WebcamViewerModel = _WebcamViewerModel with _$WebcamViewerModel;

abstract class _WebcamViewerModel with Store {
  @observable
  String password = "";

  @action
  void setPassword(String newPassword) {
    password = newPassword;
  }
}
