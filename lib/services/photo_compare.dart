import 'dart:typed_data';

import 'package:image/image.dart' as im;

/// Rough visual hint only. The organiser's tap is the decision that
/// unlocks a station.
enum PhotoSuggestion { same, different, unsure, unknown }

class PhotoHint {
  const PhotoHint(this.suggestion, {this.distance});

  final PhotoSuggestion suggestion;
  final int? distance;

  String get label => switch (suggestion) {
        PhotoSuggestion.same => '建議：似樣',
        PhotoSuggestion.different => '建議：唔似',
        PhotoSuggestion.unsure => '建議：有啲似，請再睇',
        PhotoSuggestion.unknown => '建議：未能比對',
      };

  static const String detail = '自動建議只供參考，以你嘅決定為準。';
}

PhotoHint suggestPhotoMatch(Uint8List organiser, Uint8List team) {
  if (organiser.isEmpty || team.isEmpty) {
    return const PhotoHint(PhotoSuggestion.unknown);
  }
  if (_sameBytes(organiser, team)) {
    return const PhotoHint(PhotoSuggestion.same, distance: 0);
  }
  final left = _grid(organiser);
  final right = _grid(team);
  if (left == null || right == null) {
    return _byteHint(organiser, team);
  }
  var sum = 0;
  for (var i = 0; i < left.length; i++) {
    sum += (left[i] - right[i]).abs();
  }
  final mae = sum ~/ left.length;
  if (mae <= 18) {
    return PhotoHint(PhotoSuggestion.same, distance: mae);
  }
  if (mae >= 48) {
    return PhotoHint(PhotoSuggestion.different, distance: mae);
  }
  return PhotoHint(PhotoSuggestion.unsure, distance: mae);
}

bool _sameBytes(Uint8List a, Uint8List b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

List<int>? _grid(Uint8List bytes) {
  try {
    final decoded = im.decodeImage(bytes);
    if (decoded == null) {
      return null;
    }
    final small = im.copyResize(
      decoded,
      width: 8,
      height: 8,
      interpolation: im.Interpolation.average,
    );
    final out = <int>[];
    for (var y = 0; y < small.height; y++) {
      for (var x = 0; x < small.width; x++) {
        final pixel = small.getPixel(x, y);
        out.add(pixel.r.toInt());
        out.add(pixel.g.toInt());
        out.add(pixel.b.toInt());
      }
    }
    if (out.isEmpty) {
      return null;
    }
    return out;
  } catch (_) {
    return null;
  }
}

PhotoHint _byteHint(Uint8List a, Uint8List b) {
  const samples = 24;
  var sum = 0;
  for (var i = 0; i < samples; i++) {
    final left =
        a.length == 1 ? 0 : (i * (a.length - 1) / (samples - 1)).round();
    final right =
        b.length == 1 ? 0 : (i * (b.length - 1) / (samples - 1)).round();
    sum += (a[left] - b[right]).abs();
  }
  final mae = sum ~/ samples;
  if (mae <= 8) {
    return PhotoHint(PhotoSuggestion.same, distance: mae);
  }
  if (mae >= 40) {
    return PhotoHint(PhotoSuggestion.different, distance: mae);
  }
  return PhotoHint(PhotoSuggestion.unsure, distance: mae);
}
