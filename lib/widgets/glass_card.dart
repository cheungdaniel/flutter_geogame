import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(HuntStyle.radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: HuntStyle.card,
            borderRadius: BorderRadius.circular(HuntStyle.radius),
            border: Border.all(color: HuntStyle.cardBorder),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1A2C3142),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (onTap == null) {
      return card;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HuntStyle.radius),
        child: card,
      ),
    );
  }
}
