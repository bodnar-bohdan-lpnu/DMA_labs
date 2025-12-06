import 'dart:io';

import 'package:flutter/services.dart';

import 'smart_planter_flash_plugin_platform_interface.dart';

class SmartPlanterFlash {
  static Future<bool> toggle({required bool enable}) async {
    if (!Platform.isAndroid) {
      throw PlatformException(
        code: 'UNSUPPORTED',
        message: 'Ліхтар доступний лише на Android',
      );
    }
    return SmartPlanterFlashPluginPlatform.instance.toggleFlash(enable);
  }
}
