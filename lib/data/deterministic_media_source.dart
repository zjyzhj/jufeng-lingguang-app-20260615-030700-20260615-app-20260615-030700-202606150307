import 'dart:convert';
import 'dart:typed_data';

class DeterministicMediaSource {
  const DeterministicMediaSource();

  static const List<String> seedRefs = <String>[
    'deterministic-media-amber-saw',
    'deterministic-media-blue-gauge',
    'deterministic-media-green-wrench',
    'deterministic-media-orange-drill',
  ];

  String nextRef(List<String> current) =>
      seedRefs[current.length % seedRefs.length];

  List<String> replaceRefs(List<String> current) {
    if (current.isEmpty) {
      return <String>[seedRefs.first];
    }
    final nextIndex = (seedRefs.indexOf(current.first) + 1) % seedRefs.length;
    return <String>[seedRefs[nextIndex], ...current.skip(1)];
  }

  Uint8List previewBytes(String ref) {
    return base64Decode(_pngByRef(ref));
  }

  String _pngByRef(String ref) {
    if (ref.contains('blue')) return _bluePng;
    if (ref.contains('green')) return _greenPng;
    if (ref.contains('orange')) return _orangePng;
    return _amberPng;
  }

  static const _amberPng =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';
  static const _bluePng =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+M8AAwUBAUl1p8wAAAAASUVORK5CYII=';
  static const _greenPng =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAwMBASsJTYQAAAAASUVORK5CYII=';
  static const _orangePng =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC';
}
