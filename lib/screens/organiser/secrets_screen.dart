import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class OrganiserSecretsScreen extends StatelessWidget {
  const OrganiserSecretsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final clashes = play.event.clashes();
    return OrganiserPage(
      title: '秘密地點',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text(
            '揀邊啲站可以做秘密任務。若果兩隊都揀中同一個秘密地點，又都喺嗰度影相，嗰站分數對消。',
            style: HuntStyle.body,
          ),
          const SizedBox(height: 4),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          const SizedBox(height: 8),
          if (clashes.isEmpty)
            const SoftCard(
              child: Text('而家未有兩隊撞同一個秘密地點。', style: HuntStyle.body),
            )
          else
            for (final clash in clashes)
              SoftCard(
                color: const Color(0xFFFFE3EC),
                child: Text(
                  '${stopByOrder(clash.order).name} 分數對消：${clash.teams.map(teamLabel).join('、')}',
                  style: HuntStyle.body,
                ),
              ),
          for (final stop in kTramStops) _SecretStop(order: stop.order),
        ],
      ),
    );
  }
}

class _SecretStop extends StatelessWidget {
  const _SecretStop({required this.order});

  final int order;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final stop = stopByOrder(order);
    final enabled = play.event.isSecret(order);
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${stop.order} ${stop.name}',
                  style: HuntStyle.headline.copyWith(fontSize: 18),
                ),
              ),
              Switch(
                value: enabled,
                onChanged: (value) => play.setStationSecret(order, value),
              ),
            ],
          ),
          Text(
            enabled ? '${stop.code} · 可以做秘密地點' : '${stop.code} · 普通站',
            style: HuntStyle.caption,
          ),
          if (enabled) ...<Widget>[
            const SizedBox(height: 6),
            const Text('邊隊喺呢度影咗相', style: HuntStyle.caption),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (var team = 1; team <= kTeamCount; team++)
                  FilterChip(
                    label: Text('$team'),
                    selected: play.event.team(team).station(order).secretShot,
                    onSelected: (value) =>
                        play.setSecretShot(team, order, value),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
