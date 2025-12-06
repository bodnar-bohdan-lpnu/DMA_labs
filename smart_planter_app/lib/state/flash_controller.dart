import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_planter_flash_plugin/smart_planter_flash_plugin.dart';

class FlashController extends StateNotifier<bool> {
  FlashController() : super(false);

  Future<bool> toggle() async {
    final next = !state;
    final success = await SmartPlanterFlash.toggle(enable: next);
    if (success) state = next;
    return success;
  }
}

final flashControllerProvider = StateNotifierProvider<FlashController, bool>((
  ref,
) {
  return FlashController();
});
