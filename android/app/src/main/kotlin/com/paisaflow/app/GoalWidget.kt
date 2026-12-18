package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Goal · 2×2. One goal, picked when the widget is placed. A goal that has
 * since been deleted says so rather than drawing an empty ring.
 */
class GoalWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val hidden = context.widgetHidden(id)
            val source = context.widgetSource(id, firstGoal(widgetData))
            val known = source.isNotEmpty() && widgetData.contains("goal_${source}_name")

            val views = RemoteViews(context.packageName, R.layout.widget_goal).apply {
                setTextViewText(R.id.title, widgetData.text("goal_title", "Goal"))
                if (known) {
                    val percent = widgetData.number("goal_${source}_pct")
                    setProgressBar(R.id.ring, 100, percent, false)
                    setTextViewText(R.id.percent, "$percent%")
                    setTextViewText(R.id.name, widgetData.text("goal_${source}_name"))
                    setTextViewText(
                        R.id.sub,
                        widgetData.text("goal_${source}_sub").masked(hidden),
                    )
                    setViewVisibility(R.id.percent, View.VISIBLE)
                    openOnTap(context, R.id.root, "goal/$source")
                } else {
                    setProgressBar(R.id.ring, 100, 0, false)
                    setViewVisibility(R.id.percent, View.GONE)
                    setTextViewText(
                        R.id.name,
                        widgetData.text("goal_empty_title", "No goals yet"),
                    )
                    setTextViewText(R.id.sub, widgetData.text("goal_empty_body"))
                    openOnTap(context, R.id.root, "goals")
                }
            }
            views.show(appWidgetManager, id)
        }
    }

    /** The first goal there is, for a widget placed before one was picked. */
    private fun firstGoal(widgetData: SharedPreferences): String =
        widgetData.text("goal_ids").split(",").firstOrNull { it.isNotEmpty() } ?: ""

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach(context::forgetWidget)
        super.onDeleted(context, appWidgetIds)
    }
}
