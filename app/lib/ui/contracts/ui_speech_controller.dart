import 'package:flutter/foundation.dart';

/// Availability state of offline Italian text-to-speech (`docs/adr/0001-shared-contracts.md`).
enum UiSpeechStatus { ready, speaking, noOfflineItalianVoice, unavailable }

@immutable
class UiVoiceInfo {
  const UiVoiceInfo({
    required this.name,
    required this.locale,
    required this.isOffline,
  });

  final String name;
  final String locale;
  final bool isOffline;
}

/// UI-facing contract mirroring ADR 0001 `SpeechService`.
///
/// Codex will adapt the real `flutter_tts`-backed `SpeechService` to this
/// contract (or replace via DI) in COD-003/COD-004.
abstract interface class UiSpeechController implements Listenable {
  UiSpeechStatus get status;
  double? get activeRate;
  String? get activeText;

  Future<List<UiVoiceInfo>> italianVoices();
  Future<void> speak(String text, {double rate = 1.0});
  Future<void> stop();
  Future<UiSpeechStatus> refreshStatus();
}

/// Deterministic in-memory fake for widget tests, golden tests, and previews.
class FakeUiSpeechController extends ChangeNotifier
    implements UiSpeechController {
  FakeUiSpeechController({
    UiSpeechStatus initialStatus = UiSpeechStatus.ready,
    List<UiVoiceInfo>? voices,
  }) : _status = initialStatus,
       _voices =
           voices ??
           (initialStatus == UiSpeechStatus.ready
               ? const [
                   UiVoiceInfo(
                     name: 'it-IT-offline-default',
                     locale: 'it-IT',
                     isOffline: true,
                   ),
                 ]
               : const []);

  UiSpeechStatus _status;
  List<UiVoiceInfo> _voices;
  double? _activeRate;
  String? _activeText;
  final List<({String text, double rate})> spokenHistory = [];
  int stopCount = 0;
  int refreshCount = 0;

  @override
  UiSpeechStatus get status => _status;

  @override
  double? get activeRate => _activeRate;

  @override
  String? get activeText => _activeText;

  void setStatus(UiSpeechStatus next, {List<UiVoiceInfo>? voices}) {
    _status = next;
    if (voices != null) _voices = voices;
    if (next != UiSpeechStatus.speaking) {
      _activeRate = null;
      _activeText = null;
    }
    notifyListeners();
  }

  @override
  Future<List<UiVoiceInfo>> italianVoices() async => List.unmodifiable(_voices);

  @override
  Future<void> speak(String text, {double rate = 1.0}) async {
    if (_status == UiSpeechStatus.noOfflineItalianVoice ||
        _status == UiSpeechStatus.unavailable) {
      return;
    }
    spokenHistory.add((text: text, rate: rate));
    _status = UiSpeechStatus.speaking;
    _activeRate = rate;
    _activeText = text;
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    stopCount++;
    if (_status == UiSpeechStatus.speaking) {
      _status = UiSpeechStatus.ready;
    }
    _activeRate = null;
    _activeText = null;
    notifyListeners();
  }

  @override
  Future<UiSpeechStatus> refreshStatus() async {
    refreshCount++;
    notifyListeners();
    return _status;
  }
}
