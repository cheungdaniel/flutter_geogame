import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class CaptainScreen extends StatelessWidget {
  const CaptainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final team = HuntTeam.byNumber(play.session.teamNumber);
    return PastelScaffold(
      title: '選隊長',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          if (team != null) Text(team.name, style: HuntStyle.caption),
          const SizedBox(height: 8),
          const Text('你係咪呢一隊嘅隊長？', style: HuntStyle.headline),
          const SizedBox(height: 6),
          const Text('隊長負責集合、睇時間，同確認每位隊員做完自己崗位。', style: HuntStyle.body),
          const SizedBox(height: 16),
          HuntPrimaryButton(
            label: '我是隊長',
            onPressed: () async {
              await play.setCaptain(true);
              if (context.mounted) {
                await Navigator.pushNamed(context, '/roles');
              }
            },
          ),
          const SizedBox(height: 10),
          HuntSecondaryButton(
            label: '我不是隊長',
            onPressed: () async {
              await play.setCaptain(false);
              if (context.mounted) {
                await Navigator.pushNamed(context, '/roles');
              }
            },
          ),
        ],
      ),
    );
  }
}
