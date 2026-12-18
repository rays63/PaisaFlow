package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Balance · 2×1. Net worth across every account, or one account on its
 * own when the widget was set up that way. The eye hides the figure on
 * this widget alone, and is remembered per widget.
 */
class BalanceWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val source = context.widgetSource(id, "all")
            val hidden = context.widgetHidden(id)
            // An account that has since been deleted falls back to the
            // total, so the widget keeps saying something true.
            val known = widgetData.contains("balance_${source}_amount")
            val key = if (known) source else "all"

            val views = RemoteViews(context.packageName, R.layout.widget_balance).apply {
                setTextViewText(R.id.title, widgetData.text("balance_${key}_title", "—"))
                setTextViewText(
                    R.id.amount,
                    widgetData.text("balance_${key}_amount", "—").masked(hidden),
                )
                setTextViewText(R.id.sub, widgetData.text("balance_${key}_sub"))
                setImageViewResource(
                    R.id.eye,
                    if (hidden) R.drawable.ic_widget_eye else R.drawable.ic_widget_eye_off,
                )
                openOnTap(context, R.id.root, if (key == "all") "open" else "book/$key")
                setOnClickPendingIntent(R.id.eye, WidgetEyeReceiver.toggle(context, id))
            }
            views.show(appWidgetManager, id)
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach(context::forgetWidget)
        super.onDeleted(context, appWidgetIds)
    }
}
