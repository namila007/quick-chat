package dev.quickchat.quick_chat

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews

class DialWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        manager.updateAppWidget(ids, render(context, digits(context)))
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_KEY) return super.onReceive(context, intent)
        val key = intent.getStringExtra(EXTRA_KEY) ?: return
        val next = DialState.press(digits(context), key)
        prefs(context).edit().putString(PREF_DIGITS, next).apply()
        AppWidgetManager.getInstance(context).updateAppWidget(
            ComponentName(context, DialWidgetProvider::class.java),
            render(context, next),
        )
    }

    private fun render(context: Context, digits: String): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.dial_widget)
        KEYS.forEachIndexed { index, (viewId, key) ->
            views.setOnClickPendingIntent(viewId, keyIntent(context, index, key))
        }

        val ready = DialState.canOpen(digits)
        views.setViewVisibility(R.id.open_on, visible(ready))
        views.setViewVisibility(R.id.open_off, visible(!ready))
        if (ready) {
            // Straight to WhatsApp, no hop through our app.
            val open = Intent(Intent.ACTION_VIEW, Uri.parse(DialState.link(digits)))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            views.setOnClickPendingIntent(R.id.open_on, activity(context, REQUEST_OPEN, open))
        }

        val empty = digits.isEmpty()
        views.setViewVisibility(R.id.empty_group, visible(empty))
        views.setViewVisibility(R.id.number, visible(!empty))
        views.setTextViewText(R.id.number, "+$digits")
        views.setContentDescription(
            R.id.number_box,
            if (empty) context.getString(R.string.cd_number_empty)
            else context.getString(R.string.cd_number, "+$digits"),
        )
        val app = Intent(context, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_NUMBER, digits)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        views.setOnClickPendingIntent(R.id.number_box, activity(context, REQUEST_APP, app))
        return views
    }

    private fun keyIntent(context: Context, index: Int, key: String): PendingIntent {
        val intent = Intent(context, DialWidgetProvider::class.java)
            .setAction(ACTION_KEY)
            .putExtra(EXTRA_KEY, key)
            .addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
        // A distinct request code per key: PendingIntents ignore extras when matching.
        return PendingIntent.getBroadcast(context, index, intent, FLAGS)
    }

    private fun activity(context: Context, request: Int, intent: Intent) =
        PendingIntent.getActivity(context, request, intent, FLAGS)

    private fun visible(show: Boolean) = if (show) View.VISIBLE else View.GONE

    private fun digits(context: Context) = prefs(context).getString(PREF_DIGITS, "") ?: ""

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private companion object {
        const val ACTION_KEY = "dev.quickchat.quick_chat.KEY"
        const val EXTRA_KEY = "key"
        const val PREFS = "dial_widget"
        const val PREF_DIGITS = "digits"
        const val REQUEST_OPEN = 100
        const val REQUEST_APP = 101
        const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT

        val KEYS = listOf(
            R.id.k0 to "0", R.id.k1 to "1", R.id.k2 to "2", R.id.k3 to "3", R.id.k4 to "4",
            R.id.k5 to "5", R.id.k6 to "6", R.id.k7 to "7", R.id.k8 to "8", R.id.k9 to "9",
            R.id.key_clear to DialState.CLEAR, R.id.key_del to DialState.DEL,
        )
    }
}
