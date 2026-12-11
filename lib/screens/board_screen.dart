import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';

class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final open = play.boardVisible(DateTime.now());
    return PastelScaffold(
      title: '實時分數榜',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          if (!open) ...<Widget>[
            const LockBox(title: '12:45 先公開', body: '開始係 12:00。45 分鐘之後先見到分數榜。'),
            const SizedBox(height: 8),
            HuntSecondaryButton(
              label: '測試：而家預覽',
              onPressed: () => play.setTester(board: true),
            ),
          ] else ...<Widget>[
            const Text(kDeviceOnlyNote, style: HuntStyle.caption),
            const SizedBox(height: 8),
            for (var i = 0; i < play.boardRows().length; i++)
              SoftCard(
                child: Row(
                  children: <Widget>[
                    Text('${i + 1}', style: HuntStyle.headline),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '第${_zh(play.boardRows()[i].team)}隊${play.boardRows()[i].team == play.session.teamNumber ? '（你）' : ''}',
                        style: HuntStyle.body,
                      ),
                    ),
                    Text('${play.boardRows()[i].score}',
                        style: HuntStyle.headline),
                  ],
                ),
              ),
            const SoftCard(
              child: Text('追分提示：落後可以揀較遠或者秘密地點，分數會高啲。兩隊撞同一個秘密地點又都影相，嗰站分數會對消。',
                  style: HuntStyle.body),
            ),
          ],
        ],
      ),
    );
  }
}

class PresentScreen extends StatefulWidget {
  const PresentScreen({super.key});

  @override
  State<PresentScreen> createState() => _PresentScreenState();
}

class _PresentScreenState extends State<PresentScreen> {
  final Set<String> _themes = <String>{};
  bool _examples = false;

  static const List<String> _all = <String>['職業生涯規劃', '青少年領袖', '責任感'];

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final credit =
        presentationCredit(themes: _themes.length, usedInterviews: _examples);
    return PastelScaffold(
      title: '小組匯報',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          Text(
            play.event.centreReturned
                ? '主辦已標記 16:30 返回中心。PR 負責，全隊一齊上台。'
                : '16:30 回到中心。PR 負責，全隊一齊上台。未到時間都可以先試交。',
            style: HuntStyle.body,
          ),
          const SizedBox(height: 8),
          for (final theme in _all)
            SoftCard(
              onTap: () => setState(() {
                if (!_themes.add(theme)) {
                  _themes.remove(theme);
                }
              }),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(theme, style: HuntStyle.body)),
                  if (_themes.contains(theme))
                    const Icon(Icons.check_circle, color: HuntStyle.pinkDeep),
                ],
              ),
            ),
          SoftCard(
            onTap: () => setState(() => _examples = !_examples),
            child: Row(
              children: <Widget>[
                const Expanded(child: Text('用咗沿途訪問例子', style: HuntStyle.body)),
                if (_examples)
                  const Icon(Icons.check_circle, color: HuntStyle.pinkDeep),
              ],
            ),
          ),
          Text('匯報分數 $credit', style: HuntStyle.headline),
          const SizedBox(height: 8),
          const Text('1 個主題 5 分，2 個 10 分，3 個再加訪問例子 15 分。',
              style: HuntStyle.caption),
          const SizedBox(height: 12),
          HuntPrimaryButton(
            label: '提交匯報',
            onPressed: _themes.isEmpty
                ? null
                : () async {
                    await play.submitPresentation(
                        themes: _themes.length, interviews: _examples);
                    if (context.mounted) {
                      await Navigator.pushReplacementNamed(context, '/final');
                    }
                  },
          ),
        ],
      ),
    );
  }
}

class FinalScreen extends StatelessWidget {
  const FinalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final rows = play.boardRows();
    final team = play.session.teamNumber;
    final presentation = team == null
        ? play.session.presentationScore
        : play.event.team(team).presentationPoints ??
            play.session.presentationScore;
    final manual = team == null ? 0 : play.event.team(team).manualDelta;
    final total = team == null ? play.session.totalScore : play.teamTotal(team);
    return PastelScaffold(
      title: '最終成績',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('恭喜！完成 City Hunt',
              textAlign: TextAlign.center, style: HuntStyle.headline),
          const SizedBox(height: 8),
          SoftCard(
            child: Text(
              '任務分數 ${play.session.missionScore}\n小組匯報 $presentation\n人手調整 $manual\n總分 $total',
              style: HuntStyle.headline,
            ),
          ),
          const Text('小組勝利 = 總分最高嗰隊。$kDeviceOnlyNote',
              style: HuntStyle.caption),
          for (var i = 0; i < rows.length; i++)
            SoftCard(
              child: Text(
                '${i + 1}  第${_zh(rows[i].team)}隊${rows[i].team == play.session.teamNumber ? '（你）' : ''}   ${rows[i].score}',
                style: HuntStyle.body,
              ),
            ),
          HuntPrimaryButton(
            label: '再玩一次',
            onPressed: () async {
              await play.playAgain();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}

String _zh(int n) {
  const names = <String>['', '一', '二', '三', '四', '五', '六'];
  return names[n];
}
