import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key});

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen> {
  bool _pack = false;

  static const List<(String, String, String)> _roles =
      <(String, String, String)>[
    ('leader', '隊長', '集合全隊、睇時間'),
    ('research', '資料搜集', '每站答地標問題'),
    ('finance', '財務・統計', '記開支、入分數'),
    ('photo', '拍攝師', '每站影地標同隊伍'),
    ('pr', 'PR', '訪問路人、負責匯報'),
  ];

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final selected = play.session.roleId;
    return PastelScaffold(
      title: '揀崗位',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('揀你嘅崗位。撳「包類」睇晒五個角色任務。', style: HuntStyle.body),
          const SizedBox(height: 10),
          for (var i = 0; i < _roles.length; i++)
            SoftCard(
              onTap: () => play.setRole(_roles[i].$1),
              child: Row(
                children: <Widget>[
                  _Num('${i + 1}'),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(_roles[i].$2,
                            style: HuntStyle.headline.copyWith(fontSize: 18)),
                        Text(_roles[i].$3, style: HuntStyle.caption),
                      ],
                    ),
                  ),
                  if (selected == _roles[i].$1)
                    const Icon(Icons.check_circle, color: HuntStyle.pinkDeep),
                ],
              ),
            ),
          SoftCard(
            dashed: true,
            onTap: () => setState(() => _pack = !_pack),
            child: const Row(
              children: <Widget>[
                _Num('＋'),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('包類', style: HuntStyle.headline),
                      Text('列出 5 個角色各自嘅任務', style: HuntStyle.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_pack)
            const SoftCard(
              child: Text(
                '隊長：確認每位角色完成至少 1 個任務，睇時間。\n'
                '資料搜集：答地標歷史題（10 分）。\n'
                '財務・統計：記開支、入分數。\n'
                '拍攝師：影地標／全隊相（5 分）。\n'
                'PR：訪問路人；有拍片 15，只寫低 5。\n\n'
                '任務文案係草稿，未定稿。',
                style: HuntStyle.body,
              ),
            ),
          const SizedBox(height: 6),
          HuntPrimaryButton(
            label: '開始尋寶',
            onPressed: selected == null
                ? null
                : () => Navigator.pushNamed(context, '/intro'),
          ),
        ],
      ),
    );
  }
}

class _Num extends StatelessWidget {
  const _Num(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(color: Color(0xFFF3E8FB), shape: BoxShape.circle),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.w800, color: Color(0xFF8A5FC0))),
    );
  }
}
