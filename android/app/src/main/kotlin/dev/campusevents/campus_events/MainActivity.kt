package dev.campusevents.campus_events

import android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The organizer's phone must not lock while students scan its code.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "campus_events/screen").setMethodCallHandler { call, result ->
            if (call.arguments == true) window.addFlags(FLAG_KEEP_SCREEN_ON) else window.clearFlags(FLAG_KEEP_SCREEN_ON)
            result.success(null)
        }
    }
}
