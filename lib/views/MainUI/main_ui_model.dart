import 'package:mobx/mobx.dart';

part 'main_ui_model.g.dart';

class MainUIModel = _MainUIModel with _$MainUIModel;

abstract class _MainUIModel with Store {
  @observable
  int currentIndex = 0;

  // null until the first connectivity check completes
  @observable
  bool? _isConnected;

  // null until the first /health check completes
  @observable
  bool? _isServerReachable;

  bool? get isConnected => _isConnected;

  bool? get isServerReachable => _isServerReachable;

  // Both statuses are null only while a check is in progress
  @computed
  bool get isCheckingConnection =>
      _isConnected == null && _isServerReachable == null;

  @action
  void setConnected(bool connected) {
    _isConnected = connected;
  }

  @action
  void setServerReachable(bool? reachable) {
    _isServerReachable = reachable;
  }

  @action
  void resetConnectionStatus() {
    _isConnected = null;
    _isServerReachable = null;
  }

  @action
  void setCurrentIndex(int index) {
    currentIndex = index;
  }
}
