import 'dart:convert';
import 'dart:io';

import 'package:content_tools/sha256.dart';
import 'package:test/test.dart';

void main() {
  test('FIPS 180-4 vectors', () {
    expect(sha256Hex(const []),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
    expect(sha256Hex(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    expect(
        sha256Hex(utf8.encode(
            'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq')),
        '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1');
  });

  test('matches the system tool on a real image', () {
    final f = File('${Directory.current.parent.parent.path}'
        '/content/media/lesson1/strada.webp');
    final manifest = jsonDecode(File('${Directory.current.parent.parent.path}'
            '/content/media/manifest.json')
        .readAsStringSync()) as Map;
    final entry = (manifest['images'] as List)
        .cast<Map<String, Object?>>()
        .firstWhere((i) => i['id'] == 'img_voc_strada');
    expect(sha256Hex(f.readAsBytesSync()), entry['sha256']);
  });
}
