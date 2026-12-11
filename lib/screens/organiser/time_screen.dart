import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/config/hunt_config.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/glass_card.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';

class OrganiserTimeScreen extends StatelessWidget {
  const OrganiserTimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final phase = play.event.phase;
    final status = switch (phase) {
      EventPhase.idle => '未開始',
      EventPhase.running => '進行中',
      EventPhase.paused => '已暫停',
    };
    return OrganiserPage(
      title: '活動時間',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          GlassCard(
            child: Text(
              '$kEventStartClock 開始\n$kLeaderboardClock 公開實時分數榜（開始後 45 分鐘）\n$kCentreReturnClock 返回中心',
              style: HuntStyle.body,
            ),
          ),
          const SizedBox(height: 8),
          Text('而家：$status', style: HuntStyle.headline),
          const SizedBox(height: 4),
          const Text(kDeviceOnlyNote, style: HuntStyle.caption),
          const SizedBox(height: 12),
          if (phase != EventPhase.running)
            HuntPrimaryButton(
              label: phase == EventPhase.paused ? '繼續活動' : '開始活動',
              onPressed: () => play.startEvent(),
            )
          else
            HuntPrimaryButton(
              label: '暫停活動',
              onPressed: () => play.pauseEvent(),
            ),
          const SizedBox(height: 8),
          Text(
            phase == EventPhase.paused
                ? '暫停期間，參加者唔可以交相或者完成站點。'
                : phase == EventPhase.running
                    ? '活動進行中。參加者可以交相同做任務。'
                    : '未開始之前，參加者可以睇路線，但未可以交相。',
            style: HuntStyle.caption,
          ),
          const SizedBox(height: 16),
          HuntSecondaryButton(
            label: play.event.leaderboardReleased ? '實時分數榜已發佈' : '發佈實時分數榜',
            onPressed: play.event.leaderboardReleased
                ? null
                : () => play.releaseLeaderboard(),
          ),
          const SizedBox(height: 8),
          const Text(
            '計劃 $kLeaderboardClock 先公開。到時分數榜會跟電話時鐘自動打開。你亦可以而家發佈。',
            style: HuntStyle.caption,
          ),
          const SizedBox(height: 16),
          HuntSecondaryButton(
            label: play.event.centreReturned
                ? '已標記返回中心'
                : '標記 $kCentreReturnClock 返回中心',
            onPressed: play.event.centreReturned
                ? null
                : () => play.markCentreReturn(),
          ),
          const SizedBox(height: 8),
          const Text('標記之後，匯報頁會顯示隊伍應該返到中心。', style: HuntStyle.caption),
        ],
      ),
    );
  }
}
