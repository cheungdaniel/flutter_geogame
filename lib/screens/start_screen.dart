import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    if (!play.ready) {
      return const PastelScaffold(body: Center(child: Text('載入緊…')));
    }
    final session = play.session;
    final resumed = session.hasProfile &&
        session.teamNumber != null &&
        session.roleId != null;
    return PastelScaffold(
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const SizedBox(height: 36),
          const Text('基督教勵行會安泰服務中心',
              textAlign: TextAlign.center, style: HuntStyle.caption),
          const Text('Christian Action On Tai Service Centre',
              textAlign: TextAlign.center, style: HuntStyle.caption),
          const SizedBox(height: 18),
          const Text('港島城市定向',
              textAlign: TextAlign.center, style: HuntStyle.title),
          const Text('CITY HUNT HK',
              textAlign: TextAlign.center, style: HuntStyle.headline),
          const SizedBox(height: 12),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: <Widget>[
              _Chip('領袖訓練'),
              _Chip('溝通'),
              _Chip('職業探索'),
            ],
          ),
          const SizedBox(height: 16),
          const SoftCard(
            child: Text('港島電車 · 上環 → 中環\n10 站 · 6 隊 · 秘密任務 · GPS',
                style: HuntStyle.body),
          ),
          HuntPrimaryButton(
            label: resumed ? '繼續' : '開始',
            onPressed: () {
              Navigator.pushNamed(context, resumed ? '/route' : '/register');
            },
          ),
          if (resumed)
            TextButton(
              onPressed: () async {
                await play.playAgain();
              },
              child: const Text('重新開始'),
            ),
          const SizedBox(height: 8),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('測試用（室內都可以試）', style: HuntStyle.caption),
                _TesterSwitch(
                  label: '模擬到達地點',
                  value: session.testerArrive,
                  onChanged: (value) => play.setTester(arrive: value),
                ),
                _TesterSwitch(
                  label: '預覽 12:45 分數榜',
                  value: session.previewBoard,
                  onChanged: (value) => play.setTester(board: value),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/organiser'),
            child: const Text('主辦人員'),
          ),
        ],
      ),
    );
  }
}

class _TesterSwitch extends StatelessWidget {
  const _TesterSwitch(
      {required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: HuntStyle.body)),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(999)),
      child:
          Text(label, style: HuntStyle.caption.copyWith(color: HuntStyle.ink)),
    );
  }
}
