import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/models/hunt_team.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class CaptainScreen extends StatelessWidget {
  const CaptainScreen({super.key});

  Future<void> _begin(BuildContext context) async {
    final hunt = HuntScope.of(context);
    await hunt.startHunt();
    if (context.mounted) {
      await Navigator.pushNamed(context, '/hunt');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final team = HuntTeam.byNumber(hunt.session.teamNumber);
    final isLeader = hunt.session.role == HuntRole.leader;

    return PastelScaffold(
      title: HuntCopy.captainTitle,
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          if (team != null) Text(team.name, style: HuntStyle.caption),
          const SizedBox(height: 8),
          const Text(HuntCopy.captainQuestion, style: HuntStyle.headline),
          const SizedBox(height: 8),
          const Text(HuntCopy.captainHelp, style: HuntStyle.body),
          const SizedBox(height: 20),
          HuntPrimaryButton(
            label: HuntCopy.iAmCaptain,
            onPressed: () => hunt.chooseCaptain(true),
          ),
          const SizedBox(height: 12),
          HuntSecondaryButton(
            label: HuntCopy.iAmNotCaptain,
            onPressed: () async {
              await hunt.chooseCaptain(false);
              if (context.mounted) {
                await Navigator.pushNamed(context, '/roles');
              }
            },
          ),
          if (isLeader) ...<Widget>[
            const SizedBox(height: 18),
            const GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(HuntCopy.roleLeader, style: HuntStyle.headline),
                  SizedBox(height: 8),
                  Text(HuntCopy.dutyLeader, style: HuntStyle.body),
                ],
              ),
            ),
            const SizedBox(height: 16),
            HuntPrimaryButton(
              label: HuntCopy.startHunt,
              onPressed: () => _begin(context),
            ),
          ],
        ],
      ),
    );
  }
}
