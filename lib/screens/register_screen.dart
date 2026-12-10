import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/state/play_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';
import 'package:flutter_geogame/widgets/phone_bits.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _school = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_name.text.trim().isEmpty || _school.text.trim().isEmpty) {
      setState(() => _error = '請填寫姓名同學校');
      return;
    }
    await PlayScope.of(context).setProfile(_name.text, _school.text);
    if (!mounted) {
      return;
    }
    await Navigator.pushNamed(context, '/team');
  }

  @override
  Widget build(BuildContext context) {
    return PastelScaffold(
      title: '註冊',
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const Text('輸入你嘅名同學校', style: HuntStyle.caption),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            decoration: fieldDecoration('姓名'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _school,
            decoration: fieldDecoration('學校'),
            onSubmitted: (_) => _next(),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: HuntStyle.danger)),
          ],
          const SizedBox(height: 18),
          HuntPrimaryButton(label: '下一步', onPressed: _next),
        ],
      ),
    );
  }
}
