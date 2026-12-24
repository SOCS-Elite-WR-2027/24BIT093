import 'package:flutter/widgets.dart';
import '../state/skillora_controller.dart';

export '../state/skillora_controller.dart';

/// InheritedNotifier provider exposing [SkilloraController] across the widget tree
/// without requiring external state-management packages.
class SkilloraProvider extends InheritedNotifier<SkilloraController> {
  const SkilloraProvider({
    super.key,
    required SkilloraController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Subscribes the calling widget to [SkilloraController] updates.
  static SkilloraController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<SkilloraProvider>();
    assert(provider != null, 'No SkilloraProvider found in widget tree.');
    return provider!.notifier!;
  }

  /// Reads [SkilloraController] without subscribing to rebuilds.
  static SkilloraController read(BuildContext context) {
    final widget =
        context.getElementForInheritedWidgetOfExactType<SkilloraProvider>()?.widget;
    final provider = widget as SkilloraProvider?;
    assert(provider != null, 'No SkilloraProvider found in widget tree.');
    return provider!.notifier!;
  }
}
