package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The home-screen widget: what has gone today, what is safe to spend, and
 * a tap that opens straight into a new cash-out entry.
 *
 * Everything shown is written by the app into widget storage; the widget
 * itself reads nothing else and talks to nothing.
 */
class PaisaFlowWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.paisa_flow_widget).apply {
                setTextViewText(
                    R.id.widget_today_label,
                    widgetData.getString("widget_today_label", "Spent today"),
                )
                setTextViewText(
                    R.id.widget_today,
                    widgetData.getString("widget_today", "—"),
                )
                setTextViewText(
                    R.id.widget_safe_label,
                    widgetData.getString("widget_safe_label", "Safe to spend"),
                )
                setTextViewText(
                    R.id.widget_safe,
                    widgetData.getString("widget_safe", "—"),
                )
                setTextViewText(
                    R.id.widget_add,
                    widgetData.getString("widget_add_label", "Cash out"),
                )

                // The whole card opens the app; the button goes straight to
                // a new cash-out entry.
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("paisaflow://open"),
                    ),
                )
                setOnClickPendingIntent(
                    R.id.widget_add,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("paisaflow://cash-out"),
                    ),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
