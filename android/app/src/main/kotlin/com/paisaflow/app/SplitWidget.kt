package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** Split · 2×1. What is owed to you and what you owe, across groups. */
class SplitWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.widget_split).apply {
                setTextViewText(R.id.title, widgetData.text("split_title", "Split"))
                setTextViewText(
                    R.id.owed_label,
                    widgetData.text("split_owed_label", "Owed to you"),
                )
                setTextViewText(R.id.owed, widgetData.text("split_owed", "—"))
                setTextViewText(R.id.owe_label, widgetData.text("split_owe_label", "You owe"))
                setTextViewText(R.id.owe, widgetData.text("split_owe", "—"))
                openOnTap(context, R.id.root, "split")
            }
            views.show(appWidgetManager, id)
        }
    }
}
