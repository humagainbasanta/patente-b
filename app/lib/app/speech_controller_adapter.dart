import 'package:flutter/foundation.dart';

import '../core/speech/speech_service.dart';
import '../ui/contracts/ui_speech_controller.dart';

/// Adapts COD-003's [SpeechService] (`flutter_tts`) to AG-001's reactive
/// [UiSpeechController] contract without leaking platform errors into widgets.
class SpeechServiceUiAdapter extends ChangeNotifier
    implements UiSpeechController {
  SpeechServiceUiAdapter(this._service);

  final SpeechService _service;
  UiSpeechStatus _status = UiSpeechStatus.ready;
  double? _activeRate;
  String? _activeText;
  bool _checked = false;
  bool _disposed = false;

  @override
  UiSpeechStatus get status => _status;

  @override
  double? get activeRate => _activeRate;

  @override
  String? get activeText => _activeText;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  UiSpeechStatus _mapStatus(SpeechStatus s) => switch (s) {
    SpeechStatus.unchecked || SpeechStatus.ready => UiSpeechStatus.ready,
    SpeechStatus.speaking => UiSpeechStatus.speaking,
    SpeechStatus.noOfflineItalianVoice => UiSpeechStatus.noOfflineItalianVoice,
    SpeechStatus.error => UiSpeechStatus.unavailable,
  };

  @override
  Future<List<UiVoiceInfo>> italianVoices() async {
    try {
      final voices = await _service.italianVoices();
      _checked = true;
      _status = _mapStatus(_service.status());
      _safeNotify();
      return voices
          .map(
            (v) => UiVoiceInfo(
              name: v.name,
              locale: v.locale,
              isOffline: v.isOffline,
            ),
          )
          .toList(growable: false);
    } on SpeechUnavailableException {
      _checked = true;
      _status = _mapStatus(_service.status());
      if (_status == UiSpeechStatus.ready) {
        _status = UiSpeechStatus.unavailable;
      }
      _safeNotify();
      return const [];
    }
  }

  @override
  Future<UiSpeechStatus> refreshStatus() async {
    await italianVoices();
    return _status;
  }

  @override
  Future<void> speak(String text, {double rate = 1.0}) async {
    if (!_checked) {
      await italianVoices();
      if (_status == UiSpeechStatus.noOfflineItalianVoice ||
          _status == UiSpeechStatus.unavailable) {
        return;
      }
    }
    _activeText = text;
    _activeRate = rate;
    _status = UiSpeechStatus.speaking;
    _safeNotify();
    try {
      await _service.speak(text, rate: rate);
      _status = _mapStatus(_service.status());
    } on SpeechUnavailableException {
      _status = _mapStatus(_service.status());
      if (_status == UiSpeechStatus.speaking ||
          _status == UiSpeechStatus.ready) {
        _status = UiSpeechStatus.noOfflineItalianVoice;
      }
    } finally {
      _activeText = null;
      _activeRate = null;
      _safeNotify();
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _service.stop();
    } on SpeechUnavailableException {
      // Fall through to update local status cleanly.
    } finally {
      _activeText = null;
      _activeRate = null;
      _status = _mapStatus(_service.status());
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
