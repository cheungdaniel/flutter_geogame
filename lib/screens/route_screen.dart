import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final session = play.session;
    return PastelScaffold(
      title: '路線地圖',
      actions: <Widget>[
        IconButton(
          tooltip: 'GPS',
          onPressed: () => Navigator.pushNamed(context, '/map'),
          icon: const Icon(Icons.map_outlined),
        ),
      ],
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          Text('任務 ${session.missionScore} 分', style: HuntStyle.caption),
          const Text('港島電車 · 西 → 東 · 重點上環／中環', style: HuntStyle.body),
          const SizedBox(height: 8),
          if (play.event.paused)
            const LockBox(
              title: '活動暫停',
              body: '主辦暫停咗活動。暫停期間唔可以交相或者完成站點。',
            )
          else if (!play.huntActionsOpen)
            const SoftCard(
              child: Text('主辦未開始活動。開始之後先可以交相同完成站點。', style: HuntStyle.body),
            ),
          if (!session.secretReleased)
            const LockBox(
                title: '秘密任務未開放', body: '完成 2 個地點先會開放。分數會升：5→10、10→15、15→20。')
          else
            const SoftCard(
                child: Text('秘密地點已開放。秘密站任務分數升高。', style: HuntStyle.body)),
          for (final stop in kTramStops)
            SoftCard(
              onTap: () =>
                  Navigator.pushNamed(context, '/stop', arguments: stop.order),
              child: Row(
                children: <Widget>[
                  _OrderBubble(
                      order: stop.order,
                      done: session.completedOrders.contains(stop.order)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(stop.name,
                            style: HuntStyle.headline.copyWith(fontSize: 18)),
                        Text(
                          '${stop.code} · ${stop.area}${play.event.isSecret(stop.order) ? ' · ?' : ''}',
                          style: HuntStyle.caption,
                        ),
                      ],
                    ),
                  ),
                  _StopMark(
                    unlocked: session.work(stop.order).groupPhoto,
                    status: play.photoStatus(stop.order),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 8,
            children: <Widget>[
              TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/map'),
                  child: const Text('GPS 地圖')),
              TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/board'),
                  child: const Text('分數榜')),
              TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/present'),
                  child: const Text('小組匯報')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StopMark extends StatelessWidget {
  const _StopMark({required this.unlocked, required this.status});

  final bool unlocked;
  final PhotoCheck status;

  @override
  Widget build(BuildContext context) {
    if (unlocked) {
      return const SizedBox.shrink();
    }
    final label = switch (status) {
      PhotoCheck.pending => '等候',
      PhotoCheck.rejected => '再影',
      PhotoCheck.none || PhotoCheck.correct => '未',
    };
    return Text(label, style: HuntStyle.caption);
  }
}

class _OrderBubble extends StatelessWidget {
  const _OrderBubble({required this.order, required this.done});

  final int order;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? const Color(0xFF8ED9C4) : const Color(0xFFF3E8FB),
        shape: BoxShape.circle,
      ),
      child:
          Text('$order', style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}
