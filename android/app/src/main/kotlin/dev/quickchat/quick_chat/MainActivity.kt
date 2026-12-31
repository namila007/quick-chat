package dev.quickchat.quick_chat

import android.content.Intent
import android.os.Bundle
import android.view.inputmethod.InputMethodManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pendingNumber: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // After process death the old intent comes back; don't re-apply it.
        if (savedInstanceState == null) pendingNumber = numberFrom(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "getInitialNumber") {
                    result.success(pendingNumber)
                    pendingNumber = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    // Flutter's autofocus asks for the keyboard before the window has focus, and Android ignores it.
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        val view = currentFocus
        if (!hasFocus || view == null) return
        view.post { getSystemService(InputMethodManager::class.java).showSoftInput(view, 0) }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        numberFrom(intent)?.let { channel?.invokeMethod("onNumber", it) }
    }

    // Any app can send this intent, so accept digits only.
    private fun numberFrom(intent: Intent?): String? =
        intent?.getStringExtra(EXTRA_NUMBER)?.takeIf { it.matches(DIGITS) }

    companion object {
        const val EXTRA_NUMBER = "number"
        private const val CHANNEL = "quick_chat/widget"
        private val DIGITS = Regex("[0-9]{1,${DialState.MAX_DIGITS}}")
    }
}
