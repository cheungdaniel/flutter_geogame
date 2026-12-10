import 'package:material_ui/material_ui.dart';
import 'package:flutter_geogame/state/play_controller.dart';

class PlayScope extends InheritedNotifier<PlayController> {
  const PlayScope({
    super.key,
    required PlayController controller,
    required super.child,
  }) : super(notifier: controller);

  static PlayController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PlayScope>();
    assert(scope != null, 'PlayScope missing');
    return scope!.notifier!;
  }
}
