import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'smart_planter_flash_plugin_method_channel.dart';

abstract class SmartPlanterFlashPluginPlatform extends PlatformInterface {
  /// Constructs a SmartPlanterFlashPluginPlatform.
  SmartPlanterFlashPluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static SmartPlanterFlashPluginPlatform _instance = MethodChannelSmartPlanterFlashPlugin();

  /// The default instance of [SmartPlanterFlashPluginPlatform] to use.
  ///
  /// Defaults to [MethodChannelSmartPlanterFlashPlugin].
  static SmartPlanterFlashPluginPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [SmartPlanterFlashPluginPlatform] when
  /// they register themselves.
  static set instance(SmartPlanterFlashPluginPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool> toggleFlash(bool enable) {
    throw UnimplementedError('toggleFlash() has not been implemented.');
  }
}
