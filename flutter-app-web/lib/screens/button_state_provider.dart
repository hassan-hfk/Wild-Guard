import 'package:flutter/material.dart';

class ButtonStateProvider with ChangeNotifier {
  bool _isCameraOn = false;
  bool _isVoiceOn = false;

  bool get isCameraOn => _isCameraOn;
  bool get isVoiceOn => _isVoiceOn;

  void setCamera(bool value) {
    _isCameraOn = value;
    if (value) _isVoiceOn = false;
    notifyListeners();
  }

  void setVoice(bool value) {
    _isVoiceOn = value;
    if (value) _isCameraOn = false;
    notifyListeners();
  }

  void resetAll() {
    _isCameraOn = false;
    _isVoiceOn = false;
    notifyListeners();
  }
}
