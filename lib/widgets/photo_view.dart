import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';

bool decodableImage(Uint8List? bytes) {
  if (bytes == null || bytes.length < 8) {
    return false;
  }
  if (bytes[0] == 0x89 && bytes[1] == 0x50) {
    return true;
  }
  if (bytes[0] == 0xFF && bytes[1] == 0xD8) {
    return true;
  }
  if (bytes[0] == 0x47 && bytes[1] == 0x49) {
    return true;
  }
  if (bytes.length > 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46) {
    return true;
  }
  return false;
}

class HuntPhoto extends StatelessWidget {
  const HuntPhoto({
    super.key,
    required this.bytes,
    this.height = 160,
    this.emptyLabel = '未有相片',
  });

  final Uint8List? bytes;
  final double height;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final show = decodableImage(bytes);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: const BoxDecoration(color: Color(0xCCFFFFFF)),
          child: show
              ? Image.memory(
                  bytes!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _Empty(emptyLabel),
                )
              : _Empty(emptyLabel),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child:
            Text(label, textAlign: TextAlign.center, style: HuntStyle.caption),
      ),
    );
  }
}
