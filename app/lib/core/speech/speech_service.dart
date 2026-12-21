import 'package:flutter_tts/flutter_tts.dart';

/// Android voice metadata from the platform TTS engine.
class ItalianVoice {
  const ItalianVoice({
    required this.name,
    required this.locale,
    required this.isOffline,
  });

  final String name;
  final String locale;
  final bool isOffline;
}

enum SpeechStatus { unchecked, ready, noOfflineItalianVoice, speaking, error }

class SpeechUnavailableException implements Exception {
  const SpeechUnavailableException(this.message);
  final String message;

  @override
  String toString() => 'SpeechUnavailableException: $message';
}

abstract interface class SpeechService {
  Future<List<ItalianVoice>> italianVoices();
  Future<void> speak(String text, {double rate = 1.0});
  Future<void> stop();
  SpeechStatus status();
}

/// Small boundary that keeps platform-channel behavior testable without TTS
/// hardware or an emulator.
abstract interface class TtsBackend {
  Future<List<Map<String, Object?>>> voices();
  Future<bool> setVoice(ItalianVoice voice);
  Future<void> setSpeechRate(double pluginRate);
  Future<bool> speak(String text);
  Future<void> stop();
}

class FlutterTtsBackend implements TtsBackend {
  FlutterTtsBackend() : _tts = FlutterTts();

  final FlutterTts _tts;

  @override
  Future<List<Map<String, Object?>>> voices() async {
    final result = await _tts.getVoices;
    if (result == null) return const [];
    if (result is! List) {
      throw const SpeechUnavailableException('Invalid voice list from Android');
    }
    return result
        .map((voice) => Map<String, Object?>.from(voice as Map))
        .toList();
  }

  @override
  Future<bool> setVoice(ItalianVoice voice) async =>
      await _tts.setVoice({'name': voice.name, 'locale': voice.locale}) == 1;

  @override
  Future<void> setSpeechRate(double pluginRate) async {
    await _tts.setSpeechRate(pluginRate);
  }

  @override
  Future<bool> speak(String text) async {
    await _tts.awaitSpeakCompletion(true);
    return await _tts.speak(text) == 1;
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}

/// Selects only confirmed non-network Italian voices. Unknown metadata is not
/// treated as offline; callers can show text and [offlineVoiceHint] instead.
class FlutterSpeechService implements SpeechService {
  FlutterSpeechService({TtsBackend? backend})
    : _backend = backend ?? FlutterTtsBackend();

  static const offlineVoiceHint =
      'Install an offline Italian voice in your device text-to-speech settings.';

  final TtsBackend _backend;
  SpeechStatus _status = SpeechStatus.unchecked;

  @override
  SpeechStatus status() => _status;

  @override
  Future<List<ItalianVoice>> italianVoices() async {
    try {
      final raw = await _backend.voices();
      final italian = <ItalianVoice>[];
      for (final voice in raw) {
        final name = voice['name'];
        final locale = voice['locale'];
        if (name is! String ||
            locale is! String ||
            !RegExp(r'^it(?:[-_]|$)', caseSensitive: false).hasMatch(locale)) {
          continue;
        }
        final network = voice['network_required'];
        italian.add(
          ItalianVoice(
            name: name,
            locale: locale,
            isOffline: network == '0' || network == 0 || network == false,
          ),
        );
      }
      _status = italian.any((voice) => voice.isOffline)
          ? SpeechStatus.ready
          : SpeechStatus.noOfflineItalianVoice;
      return List.unmodifiable(italian);
    } catch (error) {
      _status = SpeechStatus.error;
      throw SpeechUnavailableException(
        'Could not inspect Italian voices: $error',
      );
    }
  }

  @override
  Future<void> speak(String text, {double rate = 1.0}) async {
    if (text.trim().isEmpty) {
      throw ArgumentError.value(text, 'text', 'Speech text must not be empty');
    }
    if (!rate.isFinite || rate <= 0 || rate > 2) {
      throw RangeError.range(rate, 0, 2, 'rate');
    }
    final voices = await italianVoices();
    final offline = voices.where((voice) => voice.isOffline).toList();
    if (offline.isEmpty) {
      throw const SpeechUnavailableException(
        'No offline Italian voice is installed',
      );
    }
    final voice = offline.firstWhere(
      (voice) => voice.locale.toLowerCase().replaceAll('_', '-') == 'it-it',
      orElse: () => offline.first,
    );
    try {
      if (!await _backend.setVoice(voice)) {
        throw const SpeechUnavailableException('Italian voice is unavailable');
      }
      // flutter_tts maps Android native 1.0x to plugin rate 0.5.
      await _backend.setSpeechRate(rate / 2);
      _status = SpeechStatus.speaking;
      if (!await _backend.speak(text)) {
        throw const SpeechUnavailableException('Italian speech did not start');
      }
      _status = SpeechStatus.ready;
    } catch (error) {
      _status = SpeechStatus.error;
      if (error is SpeechUnavailableException) rethrow;
      throw SpeechUnavailableException('Italian speech failed: $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _backend.stop();
      if (_status == SpeechStatus.speaking) _status = SpeechStatus.ready;
    } catch (error) {
      _status = SpeechStatus.error;
      throw SpeechUnavailableException('Could not stop speech: $error');
    }
  }
}
