package com.lunatavern.luna_tavern

import io.flutter.embedding.android.FlutterActivity

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "luna/display")
            .setMethodCallHandler { call, result ->
                if (call.method != "chat") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val display = window.decorView.display
                val mode = display?.mode
                if (display != null && mode != null) {
                    val preferred = display.supportedModes.filter {
                        it.physicalWidth == mode.physicalWidth &&
                            it.physicalHeight == mode.physicalHeight &&
                            it.refreshRate <= 121f
                    }.maxOfOrNull { it.refreshRate } ?: 0f
                    window.attributes = window.attributes.apply {
                        preferredRefreshRate = if (call.arguments == true) preferred else 0f
                    }
                }
                result.success(null)
            }
    }
}
