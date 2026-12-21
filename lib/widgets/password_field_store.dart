import 'package:mobx/mobx.dart';

part 'password_field_store.g.dart';

/// UI state of a single [PasswordFormField].
class PasswordFieldStore = _PasswordFieldStore with _$PasswordFieldStore;

abstract class _PasswordFieldStore with Store {
  /// Whether the field shows its content in clear text.
  @observable
  bool isVisible = false;

  /// Whether the user has typed something in the field.
  @observable
  bool hasInput = false;

  @action
  void toggleVisibility() {
    isVisible = !isVisible;
  }

  @action
  void setHasInput(String value) {
    hasInput = value.isNotEmpty;
  }
}
