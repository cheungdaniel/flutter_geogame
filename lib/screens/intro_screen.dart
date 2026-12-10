import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PastelScaffold(
      title: '遊戲簡介',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('今日流程', style: HuntStyle.headline),
          const SizedBox(height: 8),
          const SoftCard(
              child: Text('12:00　開始\n集合出發，解鎖第一站', style: HuntStyle.body)),
          const SoftCard(
              child: Text('12:45　實時分數榜公開\n之後一直更新', style: HuntStyle.body)),
          const SoftCard(
              child: Text('16:30　返回中心\n小組匯報', style: HuntStyle.body)),
          const SoftCard(
            child: Text(
                '任務分數　5／10／15\n每站至少完成 1 個任務先可以離開\n影全隊相先會出任務\n\n文案係草稿，未定稿。',
                style: HuntStyle.body),
          ),
          HuntPrimaryButton(
            label: '睇路線地圖',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/route', (route) => route.isFirst),
          ),
        ],
      ),
    );
  }
}
