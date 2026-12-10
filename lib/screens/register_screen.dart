import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/l10n/hunt_copy.dart';
import 'package:flutter_geogame/state/hunt_scope.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';
import 'package:flutter_geogame/widgets/hunt_buttons.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _school = TextEditingController();
  String? _nameError;
  String? _schoolError;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) {
      return;
    }
    final session = HuntScope.of(context).session;
    _name.text = session.playerName;
    _school.text = session.school;
    _seeded = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final school = _school.text.trim();
    setState(() {
      _nameError = name.isEmpty ? HuntCopy.nameRequired : null;
      _schoolError = school.isEmpty ? HuntCopy.schoolRequired : null;
    });
    if (name.isEmpty || school.isEmpty) {
      return;
    }
    final hunt = HuntScope.of(context);
    await hunt.setProfile(name: name, school: school);
    if (!mounted) {
      return;
    }
    await Navigator.pushNamed(context, '/team');
  }

  @override
  Widget build(BuildContext context) {
    return PastelScaffold(
      title: HuntCopy.registerTitle,
      body: ListView(
        padding: HuntStyle.pagePadding,
        children: <Widget>[
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration:
                _decoration(HuntCopy.nameLabel, HuntCopy.nameHint, _nameError),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _school,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: _decoration(
                HuntCopy.schoolLabel, HuntCopy.schoolHint, _schoolError),
          ),
          const SizedBox(height: 24),
          HuntPrimaryButton(label: HuntCopy.next, onPressed: _submit),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label, String hint, String? error) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
      filled: true,
      fillColor: const Color(0xCCFFFFFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }
}
