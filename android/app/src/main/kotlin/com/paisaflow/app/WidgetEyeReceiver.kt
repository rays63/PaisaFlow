package com.paisaflow.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent

/**
 * The eye on the Balance widget.
 *
 * Hiding amounts is a property of one widget on one home screen, not of
 * the app, so it is kept here and never written back to the ledger. The
 * tap stays on the launcher: the app is not woken to answer it.
 */
class WidgetEyeReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION) return
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0)
        if (id == 0) return
        val config = context.widgetConfig()
        val now = !config.getBoolean("${KEY_HIDDEN}_$id", false)
        config.edit().putBoolean("${KEY_HIDDEN}_$id", now).apply()

        // Ask the provider to draw itself again with the new setting.
        context.sendBroadcast(
            Intent(context, BalanceWidget::class.java).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(id))
                component = ComponentName(context, BalanceWidget::class.java)
            },
        )
    }

    companion object {
        private const val ACTION = "com.paisaflow.app.TOGGLE_EYE"

        fun toggle(context: Context, id: Int): PendingIntent = PendingIntent.getBroadcast(
            context,
            id,
            Intent(context, WidgetEyeReceiver::class.java)
                .setAction(ACTION)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
