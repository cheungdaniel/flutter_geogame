import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/theme/hunt_style.dart';

class HuntPrimaryButton extends StatelessWidget {
  const HuntPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: HuntStyle.buttonMinSize.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: enabled ? HuntStyle.cta : null,
          color: enabled ? null : HuntStyle.disabledFill,
          borderRadius: BorderRadius.circular(999),
          boxShadow: enabled
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33D56B96),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(999),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: enabled ? Colors.white : HuntStyle.disabledInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'HuntSans',
                  fontFamilyFallback: HuntStyle.fontFallback,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HuntUnlockButton extends StatelessWidget {
  const HuntUnlockButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return HuntPrimaryButton(
        label: label, onPressed: enabled ? onPressed : null);
  }
}

class HuntSecondaryButton extends StatelessWidget {
  const HuntSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: HuntStyle.buttonMinSize.height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: HuntStyle.ink,
          backgroundColor: const Color(0xCCFFFFFF),
          side: const BorderSide(color: Color(0xFFFFFFFF)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            fontFamily: 'HuntSans',
            fontFamilyFallback: HuntStyle.fontFallback,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'HuntSans',
            fontFamilyFallback: HuntStyle.fontFallback,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
