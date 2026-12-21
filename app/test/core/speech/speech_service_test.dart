import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/core/speech/speech_service.dart';

class FakeTtsBackend implements TtsBackend {
  List<Map<String, Object?>> availableVoices = [];
  ItalianVoice? selectedVoice;
  double? pluginRate;
  String? spokenText;
  bool canSelectVoice = true;
  bool failListing = false;
  Completer<bool>? pendingSpeech;
  int stops = 0;

  @override
  Future<List<Map<String, Object?>>> voices() async {
    if (failListing) throw StateError('engine unavailable');
    return availableVoices;
  }

  @override
  Future<bool> setVoice(ItalianVoice voice) async {
    selectedVoice = voice;
    return canSelectVoice;
  }

  @override
  Future<void> setSpeechRate(double rate) async => pluginRate = rate;

  @override
  Future<bool> speak(String text) async {
    spokenText = text;
    return await pendingSpeech?.future ?? true;
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  test(
    'no confirmed offline Italian voice reports fallback and never speaks',
    () async {
      final backend = FakeTtsBackend()
        ..availableVoices = [
          {'name': 'online-it', 'locale': 'it-IT', 'network_required': '1'},
          {'name': 'unknown-it', 'locale': 'it-IT'},
          {'name': 'offline-en', 'locale': 'en-US', 'network_required': '0'},
        ];
      final service = FlutterSpeechService(backend: backend);
      final voices = await service.italianVoices();
      expect(voices, hasLength(2));
      expect(voices.every((voice) => !voice.isOffline), isTrue);
      expect(service.status(), SpeechStatus.noOfflineItalianVoice);
      await expectLater(
        service.speak('la strada'),
        throwsA(isA<SpeechUnavailableException>()),
      );
      expect(backend.spokenText, isNull);
      expect(
        FlutterSpeechService.offlineVoiceHint,
        contains('offline Italian'),
      );
    },
  );

  test('uses the offline it-IT voice and maps 0.75x to plugin rate', () async {
    final backend = FakeTtsBackend()
      ..availableVoices = [
        {'name': 'regional', 'locale': 'it-CH', 'network_required': '0'},
        {'name': 'online', 'locale': 'it-IT', 'network_required': '1'},
        {'name': 'local', 'locale': 'it-IT', 'network_required': '0'},
      ];
    final service = FlutterSpeechService(backend: backend);
    await service.speak('la strada', rate: 0.75);
    expect(backend.selectedVoice!.name, 'local');
    expect(backend.pluginRate, 0.375);
    expect(backend.spokenText, 'la strada');
    expect(service.status(), SpeechStatus.ready);
  });

  test(
    'speaking state stays visible until completion and stop is explicit',
    () async {
      final backend = FakeTtsBackend()
        ..availableVoices = [
          {'name': 'local', 'locale': 'it-IT', 'network_required': false},
        ]
        ..pendingSpeech = Completer<bool>();
      final service = FlutterSpeechService(backend: backend);
      final speaking = service.speak('la corsia');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(service.status(), SpeechStatus.speaking);
      await service.stop();
      expect(backend.stops, 1);
      backend.pendingSpeech!.complete(true);
      await speaking;
      expect(service.status(), SpeechStatus.ready);
    },
  );

  test('voice selection and listing failures have an error state', () async {
    final backend = FakeTtsBackend()
      ..availableVoices = [
        {'name': 'local', 'locale': 'it-IT', 'network_required': '0'},
      ]
      ..canSelectVoice = false;
    final service = FlutterSpeechService(backend: backend);
    await expectLater(
      service.speak('la strada'),
      throwsA(isA<SpeechUnavailableException>()),
    );
    expect(service.status(), SpeechStatus.error);
    backend.failListing = true;
    await expectLater(
      service.italianVoices(),
      throwsA(isA<SpeechUnavailableException>()),
    );
    expect(service.status(), SpeechStatus.error);
  });
}
