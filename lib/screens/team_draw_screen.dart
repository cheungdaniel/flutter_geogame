import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class TeamDrawScreen extends StatefulWidget {
  const TeamDrawScreen({super.key});

  @override
  State<TeamDrawScreen> createState() => _TeamDrawScreenState();
}

class _TeamDrawScreenState extends State<TeamDrawScreen> {
  Timer? _timer;
  int? _highlight;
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
    final play = PlayScope.of(context);
    final landed = play.rollTeam();
    var step = 0;
    setState(() => _spinning = true);
    _timer = Timer.periodic(const Duration(milliseconds: 90), (timer) {
      step += 1;
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (step >= 14) {
        timer.cancel();
        setState(() {
          _spinning = false;
          _highlight = landed;
          _fromDraw = true;
        });
        play.joinTeam(landed);
        return;
      }
      setState(() => _highlight = (step % 6) + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final selected = _spinning ? _highlight : play.session.teamNumber;
    final chosen = HuntTeam.byNumber(play.session.teamNumber);
    return PastelScaffold(
      title: '加入隊伍',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('今次有 6 隊。可以自己揀，或者抽籤。', style: HuntStyle.body),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.8,
            children: <Widget>[
              for (final team in HuntTeam.all())
                Material(
                  color: team.color,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: _spinning
                        ? null
                        : () {
                            setState(() {
                              _highlight = team.number;
                              _fromDraw = false;
                            });
                            play.joinTeam(team.number);
                          },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected == team.number
                              ? HuntStyle.ink
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Text(team.name, style: HuntStyle.headline),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          HuntSecondaryButton(
              label: _spinning ? '抽緊…' : '抽籤',
              onPressed: _spinning ? null : _draw),
          if (chosen != null && !_spinning) ...<Widget>[
            const SizedBox(height: 12),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(_fromDraw ? '抽籤結果' : '你嘅隊伍', style: HuntStyle.caption),
                  Text(chosen.name, style: HuntStyle.headline),
                ],
              ),
            ),
            HuntPrimaryButton(
              label: '確認隊伍',
              onPressed: () => Navigator.pushNamed(context, '/captain'),
            ),
          ],
        ],
      ),
    );
  }
}
