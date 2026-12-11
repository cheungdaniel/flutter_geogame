import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/event_state.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';
import 'package:flutter_geogame/widgets/photo_view.dart';
import 'package:image_picker/image_picker.dart';

class StopScreen extends StatefulWidget {
  const StopScreen({super.key, required this.order});

  final int order;

  @override
  State<StopScreen> createState() => _StopScreenState();
}

class _StopScreenState extends State<StopScreen> {
  TextEditingController? _research;
  TextEditingController? _pr;
  TextEditingController? _finance;
  bool _film = false;
  String? _message;

  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) {
      return;
    }
    _seeded = true;
    final work = PlayScope.of(context).session.work(widget.order);
    _research = TextEditingController(text: work.researchAnswer);
    _pr = TextEditingController(text: work.prNotes);
    _finance = TextEditingController(text: work.financeNote);
    _film = work.prFilm;
  }

  @override
  void dispose() {
    _research?.dispose();
    _pr?.dispose();
    _finance?.dispose();
    super.dispose();
  }

  Future<Uint8List?> _pick(ImageSource source) async {
    try {
      final file = await ImagePicker()
          .pickImage(source: source, imageQuality: 55, maxWidth: 1280);
      if (file == null) {
        return null;
      }
      return await file.readAsBytes();
    } catch (error) {
      debugPrint('pick failed: $error');
      if (mounted) {
        setState(() => _message = '呢部機而家影唔到，可以改喺相簿揀。');
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final stop = stopByOrder(widget.order);
    final work = play.session.work(stop.order);
    final raised = work.raised;
    final open = work.groupPhoto;
    final status = play.photoStatus(stop.order);
    final accepting = play.huntActionsOpen;
    final organiserBytes = play.event.organiserPhotos[stop.order];
    final groupBytes = play.photos.get('group-${stop.order}');
    return PastelScaffold(
      title: stop.name,
      showBack: true,
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          Text('${stop.area} · ${stop.code}', style: HuntStyle.caption),
          const SizedBox(height: 4),
          Text(stop.blurb, style: HuntStyle.body),
          const Text('任務文案係草稿，未定稿。', style: HuntStyle.caption),
          const SizedBox(height: 8),
          if (!accepting)
            LockBox(
              title: play.event.paused ? '活動暫停' : '主辦未開始活動',
              body: play.event.paused ? '暫停期間唔可以交相或者完成呢一站。' : '主辦開始之後先可以交全隊相。',
            ),
          if (play.session.testerArrive)
            const SoftCard(child: Text('測試：已模擬到達呢一站。', style: HuntStyle.body)),
          const Text('主辦相', style: HuntStyle.caption),
          const SizedBox(height: 4),
          HuntPhoto(
            bytes: organiserBytes,
            emptyLabel: '主辦未放呢一站嘅相',
          ),
          if (decodableImage(groupBytes)) ...<Widget>[
            const SizedBox(height: 8),
            const Text('你交咗嘅全隊相', style: HuntStyle.caption),
            const SizedBox(height: 4),
            HuntPhoto(bytes: groupBytes),
          ],
          if (!open) ...<Widget>[
            const SizedBox(height: 8),
            LockBox(title: _lockTitle(status), body: _lockBody(status)),
            HuntPrimaryButton(
              label: status == PhotoCheck.rejected ? '再影全隊相' : '影全隊相',
              onPressed:
                  accepting ? () => _group(play, ImageSource.camera) : null,
            ),
            const SizedBox(height: 8),
            HuntSecondaryButton(
              label: '相簿揀相',
              onPressed:
                  accepting ? () => _group(play, ImageSource.gallery) : null,
            ),
          ] else ...<Widget>[
            const SoftCard(child: Text('✓ 全隊相完成', style: HuntStyle.headline)),
            _mission(
              title: '拍攝師',
              body: stop.photoTask,
              points: missionCredit(MissionKind.photo, raised: raised),
              done: work.photo,
              child: Wrap(
                spacing: 8,
                children: <Widget>[
                  OutlinedButton(
                      onPressed: () => _missionPhoto(play, ImageSource.camera),
                      child: const Text('影相')),
                  OutlinedButton(
                      onPressed: () => _missionPhoto(play, ImageSource.gallery),
                      child: const Text('相簿')),
                ],
              ),
            ),
            _mission(
              title: '資料搜集',
              body: '${stop.researchQuestion}\n提示：${stop.researchHint}',
              points: missionCredit(MissionKind.research, raised: raised),
              done: work.research,
              child: TextField(
                controller: _research!,
                decoration: fieldDecoration('寫低答案'),
                onChanged: (value) => play.setResearch(stop.order, value),
              ),
            ),
            _mission(
              title: 'PR',
              body:
                  '訪問路人。有拍片 ${missionCredit(MissionKind.prFilm, raised: raised)} 分，只寫低 ${missionCredit(MissionKind.prNotes, raised: raised)} 分。',
              points: work.prFilm
                  ? missionCredit(MissionKind.prFilm, raised: raised)
                  : missionCredit(MissionKind.prNotes, raised: raised),
              done: work.prNotes.trim().isNotEmpty,
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _pr!,
                    minLines: 2,
                    maxLines: 4,
                    decoration: fieldDecoration('訪問紀錄'),
                    onChanged: (value) =>
                        play.setPr(stop.order, notes: value, filmed: _film),
                  ),
                  Row(
                    children: <Widget>[
                      Checkbox(
                        value: _film,
                        onChanged: (value) {
                          setState(() => _film = value ?? false);
                          play.setPr(stop.order,
                              notes: _pr!.text, filmed: value ?? false);
                        },
                      ),
                      const Expanded(child: Text('有拍片', style: HuntStyle.body)),
                    ],
                  ),
                ],
              ),
            ),
            _mission(
              title: '財務・統計',
              body: '記低呢一站使唔使錢。免費就寫「免費」。',
              points: 0,
              done: work.financeNote.trim().isNotEmpty,
              child: TextField(
                controller: _finance!,
                decoration: fieldDecoration('開支'),
                onChanged: (value) => play.setFinance(stop.order, value),
              ),
            ),
            if (work.cancelled)
              const SoftCard(
                child: Text('兩隊都喺呢個秘密地點影相，呢一站分數對消。', style: HuntStyle.body),
              ),
            if (_message != null) Text(_message!, style: HuntStyle.caption),
            Text(
                work.score.hasAnyMission
                    ? '呢站 ${work.score.points} 分'
                    : '至少完成 1 個任務先可以離開',
                style: HuntStyle.body),
            const SizedBox(height: 8),
            HuntPrimaryButton(
              label: '完成',
              onPressed: accepting && work.score.hasAnyMission
                  ? () => _finish(play, stop.order)
                  : null,
            ),
          ],
          if (_message != null && !open)
            Text(_message!, style: HuntStyle.caption),
        ],
      ),
    );
  }

  Widget _mission({
    required String title,
    required String body,
    required int points,
    required bool done,
    required Widget child,
  }) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                  child: Text(title,
                      style: HuntStyle.headline.copyWith(fontSize: 18))),
              if (points > 0) CreditPill(points),
              if (done)
                const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.check, color: Color(0xFF2E9B6A))),
            ],
          ),
          const SizedBox(height: 4),
          Text(body, style: HuntStyle.caption),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Future<void> _group(dynamic play, ImageSource source) async {
    final bytes = await _pick(source);
    if (bytes == null) {
      return;
    }
    await play.addGroupPhoto(widget.order, bytes);
  }

  Future<void> _missionPhoto(dynamic play, ImageSource source) async {
    final bytes = await _pick(source);
    if (bytes == null) {
      return;
    }
    await play.addMissionPhoto(widget.order, bytes);
  }

  String _lockTitle(PhotoCheck status) {
    switch (status) {
      case PhotoCheck.pending:
        return '等主辦核對';
      case PhotoCheck.rejected:
        return '呢張相唔正確';
      case PhotoCheck.correct:
        return '任務已解鎖';
      case PhotoCheck.none:
        return '任務未出現';
    }
  }

  String _lockBody(PhotoCheck status) {
    switch (status) {
      case PhotoCheck.pending:
        return '全隊相已交。主辦核對正確之後，呢一站嘅任務先會出現。';
      case PhotoCheck.rejected:
        return '主辦話呢張相唔啱，請再影一張全隊相。任務仍然鎖住。';
      case PhotoCheck.correct:
        return '任務已解鎖。';
      case PhotoCheck.none:
        return '影全隊相，對齊主辦嗰幅。主辦核對正確先會出任務。';
    }
  }

  Future<void> _finish(dynamic play, int order) async {
    await play.completeStop(order);
    if (!mounted) {
      return;
    }
    if (play.session.completedOrders.length >= kTramStops.length) {
      await Navigator.pushReplacementNamed(context, '/present');
      return;
    }
    await Navigator.pushReplacementNamed(context, '/dice', arguments: order);
  }
}
