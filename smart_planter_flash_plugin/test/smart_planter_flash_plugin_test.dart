import 'package:flutter_test/flutter_test.dart';
import 'package:smart_planter_flash_plugin/smart_planter_flash_plugin.dart';
import 'package:smart_planter_flash_plugin/smart_planter_flash_plugin_platform_interface.dart';
import 'package:smart_planter_flash_plugin/smart_planter_flash_plugin_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockSmartPlanterFlashPluginPlatform
    with MockPlatformInterfaceMixin
    implements SmartPlanterFlashPluginPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final SmartPlanterFlashPluginPlatform initialPlatform = SmartPlanterFlashPluginPlatform.instance;

  test('$MethodChannelSmartPlanterFlashPlugin is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelSmartPlanterFlashPlugin>());
  });

  test('getPlatformVersion', () async {
    SmartPlanterFlashPlugin smartPlanterFlashPlugin = SmartPlanterFlashPlugin();
    MockSmartPlanterFlashPluginPlatform fakePlatform = MockSmartPlanterFlashPluginPlatform();
    SmartPlanterFlashPluginPlatform.instance = fakePlatform;

    expect(await smartPlanterFlashPlugin.getPlatformVersion(), '42');
  });
}
