import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/game_session.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/services/media_controller.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class RoleTaskCard extends StatelessWidget {
  const RoleTaskCard({
    super.key,
    required this.role,
    required this.stageId,
    this.interactive = true,
  });

  final HuntRole role;
  final String stageId;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    HuntScope.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(HuntCopy.yourRole, style: HuntStyle.caption),
          const SizedBox(height: 4),
          Text(HuntCopy.roleName(role), style: HuntStyle.headline),
          const SizedBox(height: 8),
          Text(HuntCopy.roleDuty(role), style: HuntStyle.body),
          const SizedBox(height: 12),
          Text(HuntCopy.taskHeading, style: HuntStyle.caption),
          const SizedBox(height: 4),
          Text(HuntCopy.stageTask(role, stageId), style: HuntStyle.body),
          if (interactive) ...<Widget>[
            const SizedBox(height: 16),
            _RoleTools(role: role, stageId: stageId),
          ],
        ],
      ),
    );
  }
}

class _RoleTools extends StatelessWidget {
  const _RoleTools({
    required this.role,
    required this.stageId,
  });

  final HuntRole role;
  final String stageId;

  @override
  Widget build(BuildContext context) {
    switch (role) {
      case HuntRole.leader:
        return _LeaderChecks(stageId: stageId);
      case HuntRole.research:
        return _NoteBox(
          stageId: stageId,
          label: HuntCopy.researchNoteLabel,
          hint: HuntCopy.researchHint,
          read: (session) => session.researchNotes[stageId] ?? '',
          write: (hunt, text) => hunt.setResearchNote(stageId, text),
        );
      case HuntRole.finance:
        return _NoteBox(
          stageId: stageId,
          label: HuntCopy.financeNoteLabel,
          hint: HuntCopy.financeHint,
          read: (session) => session.financeNotes[stageId] ?? '',
          write: (hunt, text) => hunt.setFinanceNote(stageId, text),
        );
      case HuntRole.pr:
        return _NoteBox(
          stageId: stageId,
          label: HuntCopy.interviewLabel,
          hint: HuntCopy.interviewHint,
          read: (session) => session.interviewNotes[stageId] ?? '',
          write: (hunt, text) => hunt.setInterviewNote(stageId, text),
        );
      case HuntRole.photographer:
        return _MediaTools(stageId: stageId);
    }
  }
}

class _LeaderChecks extends StatelessWidget {
  const _LeaderChecks({required this.stageId});

  final String stageId;

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final done = hunt.session.leaderChecks[stageId] ?? const <String>[];
    return Column(
      children: <Widget>[
        _check(context, 'gathered', HuntCopy.checkGathered,
            done.contains('gathered')),
        _check(context, 'readClue', HuntCopy.checkReadClue,
            done.contains('readClue')),
        _check(context, 'rolesDone', HuntCopy.checkRolesDone,
            done.contains('rolesDone')),
      ],
    );
  }

  Widget _check(BuildContext context, String key, String label, bool value) {
    final hunt = HuntScope.of(context);
    return InkWell(
      onTap: () => hunt.toggleLeaderCheck(stageId, key),
      child: Row(
        children: <Widget>[
          Checkbox(
            value: value,
            onChanged: (_) => hunt.toggleLeaderCheck(stageId, key),
          ),
          Expanded(child: Text(label, style: HuntStyle.body)),
        ],
      ),
    );
  }
}

class _NoteBox extends StatefulWidget {
  const _NoteBox({
    required this.stageId,
    required this.label,
    required this.hint,
    required this.read,
    required this.write,
  });

  final String stageId;
  final String label;
  final String hint;
  final String Function(GameSession session) read;
  final Future<void> Function(dynamic hunt, String text) write;

  @override
  State<_NoteBox> createState() => _NoteBoxState();
}

class _NoteBoxState extends State<_NoteBox> {
  late final TextEditingController _controller;
  String _stageId = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final hunt = HuntScope.of(context);
    if (_stageId.isEmpty) {
      _stageId = widget.stageId;
      _controller = TextEditingController(text: widget.read(hunt.session));
      return;
    }
    if (_stageId != widget.stageId) {
      _stageId = widget.stageId;
      _controller.text = widget.read(hunt.session);
    }
  }

  @override
  void dispose() {
    if (_stageId.isNotEmpty) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_stageId.isEmpty) {
      return const SizedBox.shrink();
    }
    final hunt = HuntScope.of(context);
    return TextField(
      controller: _controller,
      minLines: 3,
      maxLines: 6,
      decoration: _fieldDecoration(widget.label, widget.hint),
      onChanged: (value) => widget.write(hunt, value),
    );
  }
}

class _MediaTools extends StatelessWidget {
  const _MediaTools({required this.stageId});

  final String stageId;

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final items =
        hunt.session.media.where((item) => item.stageId == stageId).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _mediaButton(context, HuntCopy.takePhoto,
                () => _pick(context, ImageSource.camera, MediaKind.photo)),
            _mediaButton(context, HuntCopy.pickPhoto,
                () => _pick(context, ImageSource.gallery, MediaKind.photo)),
            _mediaButton(context, HuntCopy.takeVideo,
                () => _pick(context, ImageSource.camera, MediaKind.video)),
            _mediaButton(context, HuntCopy.pickVideo,
                () => _pick(context, ImageSource.gallery, MediaKind.video)),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Text(HuntCopy.mediaEmpty, style: HuntStyle.caption)
        else
          for (final item in items) _MediaTile(recordId: item.id),
      ],
    );
  }

  Future<void> _pick(
      BuildContext context, ImageSource source, MediaKind kind) async {
    final hunt = HuntScope.of(context);
    final picker = ImagePicker();
    try {
      if (kind == MediaKind.photo) {
        final file = await picker.pickImage(
            source: source, imageQuality: 60, maxWidth: 1280);
        if (file == null) {
          return;
        }
        final bytes = await file.readAsBytes();
        await hunt.addMedia(
          stageId: stageId,
          kind: kind,
          name: file.name,
          bytes: bytes,
          path: file.path,
        );
      } else {
        final file = await picker.pickVideo(
            source: source, maxDuration: const Duration(seconds: 20));
        if (file == null) {
          return;
        }
        await hunt.addMedia(
          stageId: stageId,
          kind: kind,
          name: file.name,
          path: file.path,
        );
      }
    } catch (error) {
      debugPrint('Media pick failed: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(HuntCopy.mediaFailed)));
      }
    }
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.recordId});

  final String recordId;

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    MediaRecord? record;
    for (final item in hunt.session.media) {
      if (item.id == recordId) {
        record = item;
        break;
      }
    }
    if (record == null) {
      return const SizedBox.shrink();
    }
    final bytes = hunt.mediaBytes[record.id];
    final path = hunt.mediaPaths[record.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (record.kind == MediaKind.photo && bytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(bytes,
                  height: 140, width: double.infinity, fit: BoxFit.cover),
            )
          else if (record.kind == MediaKind.video && path != null)
            _VideoPreview(path: path)
          else
            Text(HuntCopy.savedWithoutPreview, style: HuntStyle.caption),
          Row(
            children: <Widget>[
              Expanded(
                  child: Text(record.name,
                      style: HuntStyle.caption,
                      overflow: TextOverflow.ellipsis)),
              TextButton(
                onPressed: () => hunt.removeMedia(record!.id),
                child: const Text(HuntCopy.remove),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  const _VideoPreview({required this.path});

  final String path;

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final controller = mediaControllerFor(widget.path);
    _controller = controller;
    controller.initialize().then((_) {
      if (mounted) {
        setState(() {});
      }
    }).catchError((Object error) {
      debugPrint('Video preview failed: $error');
      if (mounted) {
        setState(() => _failed = true);
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed || controller == null || !controller.value.isInitialized) {
      return Text(
        _failed ? HuntCopy.savedWithoutPreview : HuntCopy.loading,
        style: HuntStyle.caption,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio == 0
            ? 16 / 9
            : controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            VideoPlayer(controller),
            IconButton(
              onPressed: () {
                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }
                setState(() {});
              },
              icon: Icon(
                controller.value.isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_fill,
                color: Colors.white,
                size: 48,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _mediaButton(
    BuildContext context, String label, VoidCallback onPressed) {
  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: HuntStyle.ink,
      backgroundColor: const Color(0xCCFFFFFF),
      side: const BorderSide(color: Color(0xFFFFFFFF)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    child: Text(label),
  );
}

InputDecoration _fieldDecoration(String label, String hint) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: const Color(0xCCFFFFFF),
    alignLabelWithHint: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
  );
}
