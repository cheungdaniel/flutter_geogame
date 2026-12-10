import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/game_session.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/services/time_format.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final session = hunt.session;
    final route = hunt.route;
    final team = HuntTeam.byNumber(session.teamNumber);
    final role = session.role;
    final elapsed = formatSpoken(session.elapsedAt(DateTime.now()));

    return PastelScaffold(
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const SizedBox(height: 12),
          const Text(HuntCopy.resultsTitle,
              style: HuntStyle.caption, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          const Text(HuntCopy.resultsHeadline,
              style: HuntStyle.title, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Text(HuntCopy.appTitle,
              style: HuntStyle.body, textAlign: TextAlign.center),
          const Text(HuntCopy.organiserName,
              style: HuntStyle.caption, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${session.playerName} · ${session.school}',
                    style: HuntStyle.body),
                const SizedBox(height: 6),
                Text(
                  '${team?.name ?? ''} · ${role == null ? '' : HuntCopy.roleName(role)}',
                  style: HuntStyle.headline,
                ),
                const SizedBox(height: 12),
                Text('${HuntCopy.totalTime}：$elapsed', style: HuntStyle.body),
                Text('${HuntCopy.totalScore}：${HuntCopy.points(session.score)}',
                    style: HuntStyle.headline),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(HuntCopy.stageScores, style: HuntStyle.headline),
          const SizedBox(height: 8),
          if (route != null)
            GlassCard(
              child: Column(
                children: <Widget>[
                  for (final stage in route.stages)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                              child: Text(stage.title, style: HuntStyle.body)),
                          Text(
                            session.completedStageIds.contains(stage.id)
                                ? HuntCopy.points(stage.points)
                                : HuntCopy.noNotes,
                            style: HuntStyle.caption,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const Text(HuntCopy.roleWork, style: HuntStyle.headline),
          const SizedBox(height: 8),
          GlassCard(
              child: _RoleSummary(role: role, session: session, stageTitles: {
            for (final stage in route?.stages ?? []) stage.id: stage.title,
          })),
          const SizedBox(height: 20),
          HuntPrimaryButton(
            label: HuntCopy.playAgain,
            onPressed: () async {
              await hunt.playAgain();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _RoleSummary extends StatelessWidget {
  const _RoleSummary({
    required this.role,
    required this.session,
    required this.stageTitles,
  });

  final HuntRole? role;
  final GameSession session;
  final Map<String, String> stageTitles;

  @override
  Widget build(BuildContext context) {
    if (role == null) {
      return const Text(HuntCopy.noNotes, style: HuntStyle.body);
    }
    switch (role!) {
      case HuntRole.photographer:
        final photos =
            session.media.where((item) => item.kind == MediaKind.photo).length;
        final videos =
            session.media.where((item) => item.kind == MediaKind.video).length;
        return Text(
            '${HuntCopy.photoCount(photos)} · ${HuntCopy.videoCount(videos)}',
            style: HuntStyle.body);
      case HuntRole.pr:
        return _notes(HuntCopy.prPresent, session.interviewNotes);
      case HuntRole.finance:
        return _notes(HuntCopy.dutyFinance, session.financeNotes);
      case HuntRole.research:
        return _notes(HuntCopy.dutyResearch, session.researchNotes);
      case HuntRole.leader:
        final done = session.leaderChecks.values
            .where((items) => items.length >= 3)
            .length;
        return Text(
            '${HuntCopy.dutyLeader}\n${HuntCopy.stageProgress(done, stageTitles.length)}',
            style: HuntStyle.body);
    }
  }

  Widget _notes(String intro, Map<String, String> notes) {
    final lines = <Widget>[
      Text(intro, style: HuntStyle.body),
      const SizedBox(height: 8),
    ];
    var any = false;
    notes.forEach((stageId, text) {
      if (text.trim().isEmpty) {
        return;
      }
      any = true;
      lines
          .add(Text(stageTitles[stageId] ?? stageId, style: HuntStyle.caption));
      lines.add(Text(text, style: HuntStyle.body));
      lines.add(const SizedBox(height: 8));
    });
    if (!any) {
      lines.add(const Text(HuntCopy.noNotes, style: HuntStyle.caption));
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: lines);
  }
}
