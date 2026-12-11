import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';

class OrganiserResetScreen extends StatefulWidget {
  const OrganiserResetScreen({super.key});

  @override
  State<OrganiserResetScreen> createState() => _OrganiserResetScreenState();
}

class _OrganiserResetScreenState extends State<OrganiserResetScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    return OrganiserPage(
      title: '重設今次',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const GlassCard(
            child: Text(
              '清走各隊分數、交相、核對結果、定位同活動時間，下一輪可以重新開始。\n\n十個站嘅主辦相，同秘密地點邊啲站開住，會留低。',
              style: HuntStyle.body,
            ),
          ),
          const SizedBox(height: 8),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          const SizedBox(height: 16),
          if (_done)
            const Text('已重設。可以返回相片核對，再開新一輪。', style: HuntStyle.headline)
          else
            SizedBox(
              width: double.infinity,
              height: HuntStyle.buttonMinSize.height,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: HuntStyle.danger,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                onPressed: () async {
                  await play.resetRun();
                  if (mounted) {
                    setState(() => _done = true);
                  }
                },
                child: const Text(
                  '確認重設',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
