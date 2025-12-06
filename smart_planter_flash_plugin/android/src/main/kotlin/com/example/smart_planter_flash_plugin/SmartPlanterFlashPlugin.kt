package com.example.smart_planter_flash_plugin

import android.content.Context
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class SmartPlanterFlashPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private var cameraManager: CameraManager? = null
    private var torchId: String? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "smart_planter_flash_plugin")
        channel.setMethodCallHandler(this)
        cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        torchId = cameraManager?.cameraIdList?.firstOrNull { id ->
            val hasFlash = cameraManager
                ?.getCameraCharacteristics(id)
                ?.get(CameraCharacteristics.FLASH_INFO_AVAILABLE)
            hasFlash == true
        }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "toggle" -> {
                val enable = call.argument<Boolean>("enable") ?: false
                val id = torchId
                if (id == null) {
                    result.success(false)
                    return
                }
                try {
                    cameraManager?.setTorchMode(id, enable)
                    result.success(true)
                } catch (e: Exception) {
                    Log.e("SmartPlanterFlash", "Toggle failed", e)
                    result.success(false)
                }
            }
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
