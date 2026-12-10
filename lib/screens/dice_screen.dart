import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/game/tram_line.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key, required this.fromOrder});

  final int fromOrder;

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen> {
  Timer? _timer;
  int _face = 1;
  int _piece = 0;
  DiceLanding? _land;
  bool _rolling = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _roll() {
    if (_rolling) {
      return;
    }
    final landing = PlayScope.of(context).rollDice(widget.fromOrder);
    var tick = 0;
    setState(() {
      _rolling = true;
      _land = null;
      _piece = widget.fromOrder;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 140), (timer) {
      tick += 1;
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (tick < 8) {
        setState(() => _face = (tick % 6) + 1);
        return;
      }
      final walked = widget.fromOrder + (tick - 8);
      if (walked < landing.landOrder) {
        setState(() {
          _face = landing.steps;
          _piece = walked;
        });
        return;
      }
      timer.cancel();
      setState(() {
        _rolling = false;
        _face = landing.steps;
        _piece = landing.landOrder;
        _land = landing;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final from = stopByOrder(widget.fromOrder);
    return PastelScaffold(
      title: '搖骰仔',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('數字 = 沿電車東行幾多個站', style: HuntStyle.body),
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const <BoxShadow>[
                  BoxShadow(color: Color(0x229682C8), blurRadius: 16)
                ],
              ),
              child: Text('$_face',
                  style: const TextStyle(
                      fontSize: 56, fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
              _land == null
                  ? '撳骰仔'
                  : '${_land!.steps} 步 · 走到 ${stopByOrder(_land!.landOrder).name}',
              textAlign: TextAlign.center,
              style: HuntStyle.body),
          const SizedBox(height: 12),
          HuntPrimaryButton(
              label: _rolling ? '行緊…' : '撳骰仔',
              onPressed: _rolling ? null : _roll),
          const SizedBox(height: 12),
          for (final stop in kTramStops)
            SoftCard(
              color: stop.order == _piece ? const Color(0xFFF9C6DC) : null,
              child: Text(
                '${stop.order} ${stop.name}${stop.order == from.order ? ' · 完成' : ''}${stop.order == _piece ? ' · 棋子' : ''}',
                style: HuntStyle.body,
              ),
            ),
          if (_land != null) ...<Widget>[
            HuntPrimaryButton(
              label: '睇下一站',
              onPressed: () => Navigator.pushReplacementNamed(context, '/pick',
                  arguments: _land),
            ),
            const SizedBox(height: 8),
            HuntSecondaryButton(
              label: '改搭電車',
              onPressed: () => Navigator.pushReplacementNamed(context, '/tram',
                  arguments: widget.fromOrder),
            ),
          ],
        ],
      ),
    );
  }
}

class PickScreen extends StatelessWidget {
  const PickScreen({super.key, required this.landing});

  final DiceLanding landing;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    return PastelScaffold(
      title: '前面兩個地點',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          Text('棋子行咗 ${landing.steps} 步', style: HuntStyle.body),
          const SizedBox(height: 8),
          for (final order in landing.choiceOrders)
            SoftCard(
              onTap: () => _go(context, play, order),
              child: Text(
                  '${stopByOrder(order).order} ${stopByOrder(order).name}\n${stopByOrder(order).code}',
                  style: HuntStyle.headline),
            ),
          if (!play.session.secretReleased)
            const LockBox(title: '秘密任務地點', body: '完成 2 個地點先開放'),
        ],
      ),
    );
  }

  Future<void> _go(BuildContext context, dynamic play, int order) async {
    await play.chooseStop(order);
    if (context.mounted) {
      await Navigator.pushNamedAndRemoveUntil(
          context, '/stop', ModalRoute.withName('/route'),
          arguments: order);
    }
  }
}

class TramScreen extends StatelessWidget {
  const TramScreen({super.key, required this.fromOrder});

  final int fromOrder;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    final choices = tramChoices(fromOrder);
    return PastelScaffold(
      title: '搭電車',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('除咗骰仔，搭電車可以揀遠啲嘅站。', style: HuntStyle.body),
          const SizedBox(height: 8),
          for (final order in choices)
            SoftCard(
              onTap: () async {
                await play.chooseStop(order);
                if (context.mounted) {
                  await Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/stop',
                    ModalRoute.withName('/route'),
                    arguments: order,
                  );
                }
              },
              child: Text(
                '${stopByOrder(order).name}\n距離而家 ${stepsBetween(fromOrder, order)} 個站',
                style: HuntStyle.body,
              ),
            ),
        ],
      ),
    );
  }
}
