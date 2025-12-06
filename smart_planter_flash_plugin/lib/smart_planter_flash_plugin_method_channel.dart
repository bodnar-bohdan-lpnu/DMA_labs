import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'smart_planter_flash_plugin_platform_interface.dart';

/// An implementation of [SmartPlanterFlashPluginPlatform] that uses method channels.
class MethodChannelSmartPlanterFlashPlugin extends SmartPlanterFlashPluginPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('smart_planter_flash_plugin');

  @override
  Future<bool> toggleFlash(bool enable) async {
    final result = await methodChannel.invokeMethod<bool>(
      'toggle',
      {'enable': enable},
    );
    return result ?? false;
  }
}
