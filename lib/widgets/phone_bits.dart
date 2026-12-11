import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';

class SoftCard extends StatelessWidget {
  const SoftCard(
      {super.key,
      required this.child,
      this.color,
      this.onTap,
      this.dashed = false});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color ?? const Color(0xDBFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dashed ? const Color(0xFFB58BE0) : Colors.white,
          width: dashed ? 2 : 1,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
              color: Color(0x1A9682C8), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
    if (onTap == null) {
      return Padding(padding: const EdgeInsets.only(bottom: 10), child: box);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
            onTap: onTap, borderRadius: BorderRadius.circular(20), child: box),
      ),
    );
  }
}

class CreditPill extends StatelessWidget {
  const CreditPill(this.points, {super.key, this.raised});

  final int points;
  final int? raised;

  @override
  Widget build(BuildContext context) {
    final label = raised == null ? '$points 分' : '$points → $raised';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: const TextStyle(
              fontWeight: FontWeight.w800, color: Color(0xFF8A5FC0))),
    );
  }
}

class LockBox extends StatelessWidget {
  const LockBox({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Row(
        children: <Widget>[
          const Icon(Icons.lock_outline, color: HuntStyle.ink, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: HuntStyle.headline.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(body, style: HuntStyle.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration fieldDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}
