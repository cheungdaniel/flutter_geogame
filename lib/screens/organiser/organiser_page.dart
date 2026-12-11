import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/widgets/pastel_scaffold.dart';

class OrganiserPage extends StatelessWidget {
  const OrganiserPage({
    super.key,
    required this.title,
    required this.body,
    this.onBack,
  });

  final String title;
  final Widget body;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return PastelScaffold(
      title: title,
      showBack: true,
      onBack: onBack ?? () => Navigator.maybePop(context),
      body: body,
    );
  }
}
