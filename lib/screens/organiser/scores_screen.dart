import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class OrganiserScoresScreen extends StatelessWidget {
  const OrganiserScoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OrganiserPage(
      title: '各隊分數',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text(
            '任務分只計呢部機而家呢一隊。其他隊未有跨電話同步，可以用人手加減。匯報分係返到中心之後你評。',
            style: HuntStyle.body,
          ),
          const SizedBox(height: 4),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          const SizedBox(height: 8),
          for (var team = 1; team <= kTeamCount; team++) _TeamScore(team: team),
        ],
      ),
    );
  }
}

class _TeamScore extends StatelessWidget {
  const _TeamScore({required this.team});

  final int team;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final run = play.event.team(team);
    final here = play.session.teamNumber == team;
    final mission = here ? play.session.missionScore : 0;
    final presentation = run.presentationPoints;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${teamLabel(team)}${here ? ' · 呢部機' : ''}',
            style: HuntStyle.headline.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            '任務 $mission · 人手 ${run.manualDelta >= 0 ? '+' : ''}${run.manualDelta} · 匯報 ${presentation ?? '未評'}',
            style: HuntStyle.caption,
          ),
          Text('合計 ${play.teamTotal(team)}', style: HuntStyle.body),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final delta in const <int>[-5, -1, 1, 5])
                _MiniButton(
                  label: delta > 0 ? '+$delta' : '$delta',
                  onTap: () => play.adjustScore(team, delta),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('匯報分', style: HuntStyle.caption),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: <Widget>[
              for (final points in const <int>[0, 5, 10, 15])
                _MiniButton(
                  label: '$points',
                  filled: presentation == points,
                  onTap: () => play.setPresentationPoints(team, points),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? HuntStyle.pinkDeep : Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: filled ? Colors.white : HuntStyle.ink,
            ),
          ),
        ),
      ),
    );
  }
}
