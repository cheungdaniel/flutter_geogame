import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/ui_playground_screen.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    if (!hunt.ready) {
      return const PastelScaffold(
        body: Center(child: Text(HuntCopy.loading, style: HuntStyle.body)),
      );
    }
    if (hunt.loadError != null || hunt.route == null) {
      return const PastelScaffold(
        body: Padding(
          padding: HuntStyle.pagePadding,
          child: Center(
              child: Text(HuntCopy.loadFailed,
                  style: HuntStyle.body, textAlign: TextAlign.center)),
        ),
      );
    }

    final session = hunt.session;
    final String primaryLabel;
    final VoidCallback primary;
    if (session.isFinished) {
      primaryLabel = HuntCopy.viewResults;
      primary = () => Navigator.pushNamed(context, '/results');
    } else if (session.isStarted) {
      primaryLabel = HuntCopy.continueHunt;
      primary = () => Navigator.pushNamed(context, '/hunt');
    } else if (session.hasProfile &&
        session.teamNumber != null &&
        session.role != null) {
      primaryLabel = HuntCopy.startHunt;
      primary = () async {
        await hunt.startHunt();
        if (context.mounted) {
          await Navigator.pushNamed(context, '/hunt');
        }
      };
    } else {
      primaryLabel = HuntCopy.start;
      primary = () => Navigator.pushNamed(context, '/register');
    }

    final hasProgress = session.playerName.isNotEmpty || session.isStarted;

    return PastelScaffold(
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const SizedBox(height: 28),
          const Text(HuntCopy.organiserName,
              style: HuntStyle.caption, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Text(HuntCopy.organiserNameEn,
              style: HuntStyle.caption, textAlign: TextAlign.center),
          const SizedBox(height: 22),
          const Text(HuntCopy.appTitle,
              style: HuntStyle.title, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Text(HuntCopy.appTitleEn,
              style: HuntStyle.headline, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _Chip(HuntCopy.chipLeadership),
              _Chip(HuntCopy.chipCommunication),
              _Chip(HuntCopy.chipCareer),
            ],
          ),
          const SizedBox(height: 22),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(HuntCopy.routeLine, style: HuntStyle.body),
                SizedBox(height: 10),
                Text(HuntCopy.routeMeta, style: HuntStyle.caption),
              ],
            ),
          ),
          const SizedBox(height: 22),
          HuntPrimaryButton(label: primaryLabel, onPressed: primary),
          if (hasProgress) ...<Widget>[
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => hunt.playAgain(),
              child: const Text(HuntCopy.restart),
            ),
          ],
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(HuntCopy.previewLabel, style: HuntStyle.body),
                      SizedBox(height: 4),
                      Text(HuntCopy.previewHelp, style: HuntStyle.caption),
                    ],
                  ),
                ),
                Switch(
                  value: session.previewMode,
                  onChanged: (value) => hunt.setPreview(value),
                ),
              ],
            ),
          ),
          if (session.previewMode)
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const UiPlaygroundScreen()),
                  );
                },
                child: const Text(HuntCopy.layoutPreview),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCCFFFFFF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(label,
            style: HuntStyle.caption.copyWith(color: HuntStyle.ink)),
      ),
    );
  }
}
