package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Quick add · 4×1. Four ways into a new entry. Each lands on the form
 * with the type already chosen, which is the whole point of it.
 */
class QuickAddWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.widget_quick_add).apply {
                setTextViewText(R.id.label_in, widgetData.text("quick_in", "Cash in"))
                setTextViewText(R.id.label_out, widgetData.text("quick_out", "Cash out"))
                setTextViewText(R.id.label_move, widgetData.text("quick_move", "Transfer"))
                setTextViewText(R.id.label_scan, widgetData.text("quick_scan", "Scan"))
                openOnTap(context, R.id.act_in, "cash-in")
                openOnTap(context, R.id.act_out, "cash-out")
                openOnTap(context, R.id.act_move, "transfer")
                openOnTap(context, R.id.act_scan, "scan")
            }
            views.show(appWidgetManager, id)
        }
    }
}
