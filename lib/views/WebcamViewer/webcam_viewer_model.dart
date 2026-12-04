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

  /// Whether the password field shows its content in clear text.
  @observable
  bool isPasswordVisible = false;

  /// Whether the user has typed something in the password field.
  @computed
  bool get hasPasswordInput => password.isNotEmpty;

  @action
  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
  }
}
