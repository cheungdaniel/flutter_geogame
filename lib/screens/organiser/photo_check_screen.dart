import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/services/photo_compare.dart';
import 'package:flutter_geogame/state/play_controller.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';
import 'package:flutter_geogame/widgets/photo_view.dart';

class PhotoCheckScreen extends StatefulWidget {
  const PhotoCheckScreen({super.key});

  @override
  State<PhotoCheckScreen> createState() => _PhotoCheckScreenState();
}

class _PhotoCheckScreenState extends State<PhotoCheckScreen> {
  int team = 1;
  int order = 5;
  bool _seeded = false;
  PhotoHint? hint;
  String? _compared;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final play = PlayScope.of(context);
    if (!_seeded) {
      _seeded = true;
      _pickDefault(play);
    }
    _requestCompare(play);
  }

  void _pickDefault(PlayController play) {
    final pending = play.event.pendingSlots();
    if (pending.isNotEmpty) {
      team = pending.first.team;
      order = pending.first.order;
      return;
    }
    team = play.session.teamNumber ?? 1;
    order = play.session.currentOrder;
  }

  void _requestCompare(PlayController play) {
    final organiser = play.event.organiserPhotos[order];
    final shot = play.event.team(team).station(order).photo;
    final key = '$team|$order|${_sig(organiser)}|${_sig(shot)}';
    if (key == _compared) {
      return;
    }
    _compared = key;
    if (organiser == null ||
        organiser.isEmpty ||
        shot == null ||
        shot.isEmpty) {
      hint = null;
      return;
    }
    hint = suggestPhotoMatch(organiser, shot);
  }

  String _sig(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) {
      return '0';
    }
    return '${bytes.length}:${bytes.first}:${bytes[bytes.length ~/ 2]}:${bytes.last}';
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final stop = stopByOrder(order);
    final status = play.event.team(team).station(order).status;
    final organiser = play.event.organiserPhotos[order];
    final shot = play.event.team(team).station(order).photo;
    final pending = play.event.pendingSlots();
    final canJudge = status != PhotoCheck.none;
    return OrganiserPage(
      title: '相片核對',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text(
            '對住主辦相，睇隊伍交嚟嘅全隊相。正確先解鎖該站任務。',
            style: HuntStyle.body,
          ),
          const SizedBox(height: 4),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          const SizedBox(height: 10),
          if (pending.isNotEmpty) ...<Widget>[
            Text('待核對 ${pending.length}', style: HuntStyle.caption),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final slot in pending)
                  _PendingChip(
                    label: '${slot.team} ${stopByOrder(slot.order).name}',
                    selected: slot.team == team && slot.order == order,
                    onTap: () => _select(slot.team, slot.order),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: <Widget>[
              for (var number = 1; number <= 6; number++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _TeamDot(
                      number: number,
                      selected: number == team,
                      onTap: () => _select(number, order),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xCCFFFFFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButton<int>(
                isExpanded: true,
                value: order,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(16),
                items: <DropdownMenuItem<int>>[
                  for (final item in kTramStops)
                    DropdownMenuItem<int>(
                      value: item.order,
                      child: Text(
                        '${item.order} ${item.name} ${item.code}',
                        overflow: TextOverflow.ellipsis,
                        style: HuntStyle.body,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _select(team, value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('${teamLabel(team)} · ${stop.name}', style: HuntStyle.headline),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _Pane(title: '主辦相', bytes: organiser),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Pane(title: '隊伍交相', bytes: shot),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SoftCard(
            color: _statusColor(status),
            child: Text(_statusLine(status, organiser, shot, hint),
                style: HuntStyle.body),
          ),
          HuntPrimaryButton(
            label: '正確',
            onPressed: canJudge
                ? () => play.judgePhoto(
                      team: team,
                      order: order,
                      correct: true,
                    )
                : null,
          ),
          const SizedBox(height: 8),
          HuntSecondaryButton(
            label: '唔正確',
            onPressed: canJudge
                ? () => play.judgePhoto(
                      team: team,
                      order: order,
                      correct: false,
                    )
                : null,
          ),
          const SizedBox(height: 16),
          const Text('其他控制', style: HuntStyle.caption),
          const SizedBox(height: 8),
          for (final link in _links)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                onTap: () => Navigator.pushNamed(context, link.route),
                child: Row(
                  children: <Widget>[
                    Icon(link.icon, color: HuntStyle.pinkDeep),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(link.title,
                              style: HuntStyle.body
                                  .copyWith(fontWeight: FontWeight.w800)),
                          Text(link.subtitle, style: HuntStyle.caption),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: HuntStyle.inkSoft),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _select(int nextTeam, int nextOrder) {
    setState(() {
      team = nextTeam;
      order = nextOrder;
      hint = null;
      _compared = null;
    });
    _requestCompare(PlayScope.of(context));
  }
}

class _Link {
  const _Link(this.route, this.title, this.subtitle, this.icon);

  final String route;
  final String title;
  final String subtitle;
  final IconData icon;
}

const List<_Link> _links = <_Link>[
  _Link('/organiser/time', '活動時間', '開始、暫停、12:45 分數榜、16:30 返回', Icons.schedule),
  _Link('/organiser/references', '主辦相片', '每個電車站放一幅現場相',
      Icons.photo_camera_outlined),
  _Link('/organiser/scores', '各隊分數', '人手加減同匯報分', Icons.emoji_events_outlined),
  _Link('/organiser/secrets', '秘密地點', '揀站。兩隊同點影相就對消', Icons.explore_outlined),
  _Link('/organiser/map', '隊伍位置', '睇呢部機收到嘅定位', Icons.place_outlined),
  _Link('/organiser/reset', '重設今次', '清走呢一輪，準備下一輪', Icons.restart_alt),
];

class _Pane extends StatelessWidget {
  const _Pane({required this.title, required this.bytes});

  final String title;
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: HuntStyle.caption),
        const SizedBox(height: 4),
        HuntPhoto(bytes: bytes, height: 200, emptyLabel: '未有'),
      ],
    );
  }
}

class _TeamDot extends StatelessWidget {
  const _TeamDot({
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? HuntStyle.pinkDeep : const Color(0xCCFFFFFF),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '$number',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : HuntStyle.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingChip extends StatelessWidget {
  const _PendingChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF8EC5F0) : const Color(0xCCFFFFFF),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(label, style: HuntStyle.caption),
        ),
      ),
    );
  }
}

String _statusLine(
  PhotoCheck status,
  Uint8List? organiser,
  Uint8List? shot,
  PhotoHint? hint,
) {
  final suggestion = (organiser != null &&
          organiser.isNotEmpty &&
          shot != null &&
          shot.isNotEmpty)
      ? (hint == null ? '未能比對。' : '${hint.label}。${PhotoHint.detail}')
      : organiser == null || organiser.isEmpty
          ? '未有主辦相。可以去「主辦相片」先放低。'
          : '呢隊未交相。';
  final decision = switch (status) {
    PhotoCheck.none => '任務未解鎖。',
    PhotoCheck.pending => '等候你核對。未核對前任務唔會出現。',
    PhotoCheck.correct => '你已核對正確。呢一站任務已解鎖。',
    PhotoCheck.rejected => '你已標記唔正確。任務仍然鎖住，隊伍可以再交相。',
  };
  return '$suggestion\n$decision';
}

Color _statusColor(PhotoCheck status) {
  switch (status) {
    case PhotoCheck.correct:
      return const Color(0xFFDDF6EA);
    case PhotoCheck.rejected:
      return const Color(0xFFFFE3EC);
    case PhotoCheck.pending:
      return const Color(0xFFE5F2FF);
    case PhotoCheck.none:
      return const Color(0xDBFFFFFF);
  }
}
