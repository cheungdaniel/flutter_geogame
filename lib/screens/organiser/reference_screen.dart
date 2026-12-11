import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';
import 'package:flutter_geogame/widgets/photo_view.dart';
import 'package:image_picker/image_picker.dart';

class OrganiserReferenceScreen extends StatefulWidget {
  const OrganiserReferenceScreen({super.key});

  @override
  State<OrganiserReferenceScreen> createState() =>
      _OrganiserReferenceScreenState();
}

class _OrganiserReferenceScreenState extends State<OrganiserReferenceScreen> {
  String? _message;

  Future<void> _pick(int order, ImageSource source) async {
    try {
      final file = await ImagePicker()
          .pickImage(source: source, imageQuality: 55, maxWidth: 1280);
      if (file == null || !mounted) {
        return;
      }
      final bytes = await file.readAsBytes();
      await PlayScope.of(context).setOrganiserPhoto(order, bytes);
      if (mounted) {
        setState(() => _message = null);
      }
    } catch (error) {
      debugPrint('organiser photo failed: $error');
      if (mounted) {
        setState(() => _message = '呢部機而家影唔到，可以改喺相簿揀。');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    return OrganiserPage(
      title: '主辦相片',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text(
            '每個電車站放一幅現場相。隊伍要影全隊相對齊呢幅，你核對正確之後，該站任務先出現。',
            style: HuntStyle.body,
          ),
          const SizedBox(height: 4),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          if (_message != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(_message!, style: HuntStyle.caption),
          ],
          const SizedBox(height: 8),
          for (final stop in kTramStops)
            _StopPhoto(
              stop: stop,
              bytes: play.event.organiserPhotos[stop.order],
              onCamera: () => _pick(stop.order, ImageSource.camera),
              onGallery: () => _pick(stop.order, ImageSource.gallery),
              onClear: play.event.organiserPhotos.containsKey(stop.order)
                  ? () => play.clearOrganiserPhoto(stop.order)
                  : null,
            ),
        ],
      ),
    );
  }
}

class _StopPhoto extends StatelessWidget {
  const _StopPhoto({
    required this.stop,
    required this.bytes,
    required this.onCamera,
    required this.onGallery,
    required this.onClear,
  });

  final TramStop stop;
  final Uint8List? bytes;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('${stop.order} ${stop.name}',
              style: HuntStyle.headline.copyWith(fontSize: 18)),
          Text('${stop.code} · ${stop.area}', style: HuntStyle.caption),
          const SizedBox(height: 8),
          HuntPhoto(bytes: bytes, height: 140, emptyLabel: '未放主辦相'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OutlinedButton(onPressed: onCamera, child: const Text('影相')),
              OutlinedButton(onPressed: onGallery, child: const Text('相簿')),
              if (onClear != null)
                TextButton(onPressed: onClear, child: const Text('清除')),
            ],
          ),
        ],
      ),
    );
  }
}
