import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/game_session.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/models/stage.dart';
import 'package:flutter_geogame/services/location_service.dart';
import 'package:flutter_geogame/services/time_format.dart';
import 'package:flutter_geogame/state/hunt_controller.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/hunt_map.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/role_task_card.dart';

class HuntScreen extends StatefulWidget {
  const HuntScreen({super.key});

  @override
  State<HuntScreen> createState() => _HuntScreenState();
}

class _HuntScreenState extends State<HuntScreen> {
  final LocationService _location = LocationService();
  Timer? _clock;
  String? _feedback;
  bool _showOthers = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _startLocation());
  }

  Future<void> _startLocation() async {
    if (!mounted) {
      return;
    }
    final hunt = HuntScope.of(context);
    if (hunt.session.previewMode) {
      return;
    }
    await _location.start(
      onFix: (
          {required double latitude,
          required double longitude,
          double? accuracyMeters}) {
        if (mounted) {
          HuntScope.of(context).onLocation(
            latitude: latitude,
            longitude: longitude,
            accuracyMeters: accuracyMeters,
          );
        }
      },
      onProblem: ({required bool denied, required bool serviceOff}) {
        if (mounted) {
          HuntScope.of(context)
              .onLocationProblem(denied: denied, serviceOff: serviceOff);
        }
      },
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    _location.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final route = hunt.route;
    final stage = hunt.currentStage;
    final role = hunt.session.role;
    if (route == null || stage == null || role == null) {
      return PastelScaffold(
        title: HuntCopy.appTitle,
        body: Padding(
          padding: HuntStyle.pagePadding,
          child: HuntPrimaryButton(
            label: HuntCopy.start,
            onPressed: () =>
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
          ),
        ),
      );
    }

    final visible =
        route.stages.where((item) => item.order <= stage.order).toList();
    final team = HuntTeam.byNumber(hunt.session.teamNumber);

    return PastelScaffold(
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: _Hud(
              clock: formatClock(hunt.session.elapsedAt(DateTime.now())),
              score: '${hunt.session.score}',
              stage: HuntCopy.stageProgress(stage.order, route.stages.length),
              meta: '${team?.name ?? ''} · ${HuntCopy.roleName(role)}',
            ),
          ),
          SizedBox(
            height: 230,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HuntMap(
                stages: visible,
                currentStageId: stage.id,
                initialLatitude: stage.latitude,
                initialLongitude: stage.longitude,
                initialZoom: 16,
                userLatitude: hunt.latitude,
                userLongitude: hunt.longitude,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: HuntStyle.pagePadding,
              children: <Widget>[
                StageTitle(stage: stage),
                const SizedBox(height: 12),
                Text(_banner(hunt, stage), style: HuntStyle.body),
                if (_feedback != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(_feedback!,
                      style:
                          HuntStyle.body.copyWith(color: HuntStyle.pinkDeep)),
                ],
                const SizedBox(height: 12),
                HuntUnlockButton(
                  label: HuntCopy.answerButton,
                  enabled: hunt.canUnlock,
                  onPressed: () => _ask(hunt, stage),
                ),
                if (hunt.locationLock == LocationLock.denied ||
                    hunt.locationLock == LocationLock.serviceOff) ...<Widget>[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () async {
                      if (kIsWeb) {
                        setState(() => _feedback = HuntCopy.webLocationHelp);
                        return;
                      }
                      await _location.openSettings();
                    },
                    child: const Text(HuntCopy.openLocationSettings),
                  ),
                ],
                const SizedBox(height: 16),
                RoleTaskCard(role: role, stageId: stage.id),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _showClue(stage),
                    icon: const Icon(Icons.lightbulb_outline),
                    label: const Text(HuntCopy.clueButton),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _showOthers = !_showOthers),
                  child: const Text(HuntCopy.otherRoles),
                ),
                if (_showOthers)
                  for (final other in HuntRole.values
                      .where((item) => item != role)) ...<Widget>[
                    RoleTaskCard(
                        role: other, stageId: stage.id, interactive: false),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _banner(HuntController hunt, Stage stage) {
    if (hunt.session.previewMode) {
      return HuntCopy.previewBanner;
    }
    switch (hunt.locationLock) {
      case LocationLock.preview:
        return HuntCopy.previewBanner;
      case LocationLock.serviceOff:
        return HuntCopy.locService;
      case LocationLock.denied:
        return HuntCopy.locDenied;
      case LocationLock.noFix:
        return HuntCopy.locFixing;
      case LocationLock.inaccurate:
        return HuntCopy.locInaccurate((hunt.accuracyMeters ?? 0).round());
      case LocationLock.tooFar:
        return HuntCopy.distanceRemaining((hunt.distanceMeters ?? 0).round());
      case LocationLock.warmingUp:
        return HuntCopy.warming;
      case LocationLock.ready:
        return HuntCopy.arrived;
    }
  }

  Future<void> _showClue(Stage stage) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HuntStyle.radius)),
          title: const Text(HuntCopy.clueTitle),
          content: Text(stage.clueText, style: HuntStyle.body),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(HuntCopy.close),
            ),
          ],
        );
      },
    );
  }

  Future<void> _ask(HuntController hunt, Stage stage) async {
    final outcome = await showDialog<AnswerOutcome>(
      context: context,
      builder: (dialogContext) {
        return _AnswerDialog(
          clue: stage.clueText,
          onSubmit: hunt.submitAnswer,
        );
      },
    );
    if (!mounted || outcome == null) {
      return;
    }
    if (outcome == AnswerOutcome.finished) {
      await Navigator.pushReplacementNamed(context, '/results');
      return;
    }
    setState(() => _feedback = HuntCopy.answerCorrect);
  }
}

class _Hud extends StatelessWidget {
  const _Hud({
    required this.clock,
    required this.score,
    required this.stage,
    required this.meta,
  });

  final String clock;
  final String score;
  final String stage;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _stat(HuntCopy.timeLabel, clock),
              _stat(HuntCopy.scoreLabel, score),
              _stat(HuntCopy.stageLabel, stage),
            ],
          ),
          const SizedBox(height: 4),
          Text(meta, style: HuntStyle.caption),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(label, style: HuntStyle.caption),
          Text(value, style: HuntStyle.headline.copyWith(fontSize: 18)),
        ],
      ),
    );
  }
}

class _AnswerDialog extends StatefulWidget {
  const _AnswerDialog({required this.clue, required this.onSubmit});

  final String clue;
  final Future<AnswerOutcome> Function(String answer) onSubmit;

  @override
  State<_AnswerDialog> createState() => _AnswerDialogState();
}

class _AnswerDialogState extends State<_AnswerDialog> {
  final TextEditingController _answer = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final outcome = await widget.onSubmit(_answer.text);
    if (!mounted) {
      return;
    }
    if (outcome == AnswerOutcome.wrong) {
      setState(() {
        _busy = false;
        _error = HuntCopy.answerWrong;
      });
      return;
    }
    if (outcome == AnswerOutcome.empty) {
      setState(() {
        _busy = false;
        _error = HuntCopy.answerEmpty;
      });
      return;
    }
    if (outcome == AnswerOutcome.locked) {
      setState(() => _busy = false);
      return;
    }
    Navigator.pop(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HuntStyle.radius)),
      title: const Text(HuntCopy.answerTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.clue, style: HuntStyle.body),
          const SizedBox(height: 12),
          TextField(
            controller: _answer,
            autofocus: true,
            decoration: InputDecoration(
              hintText: HuntCopy.answerHint,
              errorText: _error,
              filled: true,
              fillColor: const Color(0xFFF7F1F6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text(HuntCopy.cancel),
        ),
        TextButton(
          onPressed: _busy ? null : _submit,
          child: const Text(HuntCopy.confirm),
        ),
      ],
    );
  }
}
