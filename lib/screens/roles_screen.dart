import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/models/hunt_role.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key});

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen> {
  bool _drawing = false;

  Future<void> _begin() async {
    final hunt = HuntScope.of(context);
    await hunt.startHunt();
    if (!mounted) {
      return;
    }
    await Navigator.pushNamed(context, '/hunt');
  }

  Future<void> _draw() async {
    if (_drawing) {
      return;
    }
    setState(() => _drawing = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) {
      return;
    }
    final hunt = HuntScope.of(context);
    await hunt.assignRole(hunt.rollRole());
    if (mounted) {
      setState(() => _drawing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hunt = HuntScope.of(context);
    final selected = hunt.session.role;
    final choices = HuntRole.values.where((role) => role != HuntRole.leader);

    return PastelScaffold(
      title: HuntCopy.rolesTitle,
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text(HuntCopy.rolesHelp, style: HuntStyle.body),
          const SizedBox(height: 16),
          for (final role in choices) ...<Widget>[
            GlassCard(
              onTap: _drawing ? null : () => hunt.assignRole(role),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(HuntCopy.roleName(role),
                            style: HuntStyle.headline),
                        const SizedBox(height: 4),
                        Text(HuntCopy.roleDuty(role), style: HuntStyle.caption),
                      ],
                    ),
                  ),
                  if (selected == role)
                    const Icon(Icons.check_circle, color: HuntStyle.pinkDeep),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          HuntSecondaryButton(
            label: _drawing ? HuntCopy.drawing : HuntCopy.drawRole,
            onPressed: _drawing ? null : _draw,
          ),
          if (selected != null && selected != HuntRole.leader) ...<Widget>[
            const SizedBox(height: 16),
            HuntPrimaryButton(label: HuntCopy.confirmRole, onPressed: _begin),
          ],
        ],
      ),
    );
  }
}
