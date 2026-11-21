import 'package:mobx/mobx.dart';

part './profile_image_model.g.dart';

// Profile image of the current session, shared through GetIt so every page
// showing it (e.g. the home app bar) is updated when it changes.
// It's not persisted: it's downloaded from the backend when the app starts
class ProfileImage = _ProfileImage with _$ProfileImage;

abstract class _ProfileImage with Store {
  // Base64 encoded image. Empty while it's not loaded yet
  @observable
  String _image = '';

  String get image => _image;

  @action
  void setImage(String image) {
    _image = image;
  }

  @action
  void clear() {
    _image = '';
  }
}
