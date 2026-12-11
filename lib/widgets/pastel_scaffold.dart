import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';

class PastelScaffold extends StatelessWidget {
  const PastelScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.showBack = false,
    this.onBack,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;

  /// Always show a back button, including when this page is the first route.
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: HuntStyle.background),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: title == null
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                foregroundColor: HuntStyle.ink,
                automaticallyImplyLeading: !showBack,
                leading: showBack
                    ? IconButton(
                        tooltip: '返回',
                        onPressed: onBack ?? () => Navigator.maybePop(context),
                        icon: const BackButtonIcon(),
                      )
                    : null,
                title: Text(title!, style: HuntStyle.headline),
                actions: actions,
              ),
        body: SafeArea(
          top: title == null,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: HuntStyle.pageMaxWidth),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
