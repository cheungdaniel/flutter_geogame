import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/screens/organiser/organiser_page.dart';
import 'package:flutter_geogame/state/play_controller.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class OrganiserGuard extends StatelessWidget {
  const OrganiserGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    if (!play.organiserUnlocked) {
      return const OrganiserGate();
    }
    return child;
  }
}

class OrganiserGate extends StatefulWidget {
  const OrganiserGate({super.key});

  @override
  State<OrganiserGate> createState() => _OrganiserGateState();
}

class _OrganiserGateState extends State<OrganiserGate> {
  final TextEditingController _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final play = PlayScope.of(context);
    return OrganiserPage(
      title: '主辦後台',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('參加者請按返回。', style: HuntStyle.body),
          const SizedBox(height: 8),
          const Text('輸入主辦密碼，先可以核對相片同控制活動。', style: HuntStyle.caption),
          const SizedBox(height: 16),
          TextField(
            key: const Key('organiser-code'),
            controller: _code,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: fieldDecoration('主辦密碼'),
            onSubmitted: (_) => _enter(play),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(
                color: HuntStyle.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 16),
          HuntPrimaryButton(
            label: '進入',
            onPressed: () => _enter(play),
          ),
        ],
      ),
    );
  }

  void _enter(PlayController play) {
    final ok = play.tryUnlock(_code.text);
    if (!mounted || ok) {
      return;
    }
    setState(() => _error = '密碼唔正確');
  }
}
