package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * This month · 2×2. What came in, what went out, how much of what came in
 * went back out, and what was kept. A month that kept nothing gets no
 * badge: an empty chip says less than no chip at all.
 */
class MonthWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val hidden = context.widgetHidden(id)
            val saved = widgetData.text("month_saved")
            val views = RemoteViews(context.packageName, R.layout.widget_month).apply {
                setTextViewText(R.id.title, widgetData.text("month_title", "This month"))
                setTextViewText(R.id.in_label, widgetData.text("month_in_label", "Cash in"))
                setTextViewText(
                    R.id.in_amount,
                    widgetData.text("month_in", "—").masked(hidden),
                )
                setTextViewText(R.id.out_label, widgetData.text("month_out_label", "Cash out"))
                setTextViewText(
                    R.id.out_amount,
                    widgetData.text("month_out", "—").masked(hidden),
                )
                setProgressBar(R.id.bar, 100, widgetData.number("month_pct"), false)
                setViewVisibility(
                    R.id.saved_chip,
                    if (saved.isEmpty()) View.GONE else View.VISIBLE,
                )
                setTextViewText(R.id.saved, saved)
                openOnTap(context, R.id.root, "insights")
            }
            views.show(appWidgetManager, id)
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach(context::forgetWidget)
        super.onDeleted(context, appWidgetIds)
    }
}
