import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/state/hunt_controller.dart';

class HuntScope extends InheritedNotifier<HuntController> {
  const HuntScope({
    super.key,
    required HuntController controller,
    required super.child,
  }) : super(notifier: controller);

  static HuntController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HuntScope>();
    assert(scope != null, 'HuntScope missing');
    return scope!.notifier!;
  }
}
