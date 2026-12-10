import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class TeamDrawScreen extends StatefulWidget {
  const TeamDrawScreen({super.key});

  @override
  State<TeamDrawScreen> createState() => _TeamDrawScreenState();
}

class _TeamDrawScreenState extends State<TeamDrawScreen> {
  Timer? _timer;
  int? _spinningOn;
  bool _spinning = false;
  bool _fromDraw = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _draw() {
    if (_spinning) {
      return;
    }
    final hunt = HuntScope.of(context);
    final landed = hunt.rollTeamNumber();
    var step = 0;
    setState(() => _spinning = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 90), (timer) {
      step += 1;
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (step >= 16) {
        timer.cancel();
        setState(() {
          _spinning = false;
          _spinningOn = landed;
          _fromDraw = true;
        });
        hunt.joinTeam(landed);
        return;
      }
      setState(() => _spinningOn = (step % kTeamCount) + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final teams = HuntTeam.all();
    final selected = _spinning ? _spinningOn : hunt.session.teamNumber;
    final chosen = HuntTeam.byNumber(hunt.session.teamNumber);

    return PastelScaffold(
      title: HuntCopy.teamTitle,
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          Text(HuntCopy.teamIntro(kTeamCount), style: HuntStyle.body),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: <Widget>[
              for (final team in teams)
                _TeamChip(
                  team: team,
                  selected: selected == team.number,
                  onTap: _spinning
                      ? null
                      : () {
                          setState(() {
                            _spinningOn = team.number;
                            _fromDraw = false;
                          });
                          hunt.joinTeam(team.number);
                        },
                ),
            ],
          ),
          const SizedBox(height: 16),
          HuntSecondaryButton(
            label: _spinning ? HuntCopy.drawing : HuntCopy.draw,
            onPressed: _spinning ? null : _draw,
          ),
          if (chosen != null && !_spinning) ...<Widget>[
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(_fromDraw ? HuntCopy.drawResult : HuntCopy.yourTeam,
                      style: HuntStyle.caption),
                  const SizedBox(height: 4),
                  Text(chosen.name, style: HuntStyle.headline),
                ],
              ),
            ),
            const SizedBox(height: 16),
            HuntPrimaryButton(
              label: HuntCopy.confirmTeam,
              onPressed: () => Navigator.pushNamed(context, '/captain'),
            ),
          ],
        ],
      ),
    );
  }
}

class _TeamChip extends StatelessWidget {
  const _TeamChip({
    required this.team,
    required this.selected,
    required this.onTap,
  });

  final HuntTeam team;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: team.color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? HuntStyle.ink : Colors.white,
              width: selected ? 3 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(team.name, style: HuntStyle.headline),
        ),
      ),
    );
  }
}
