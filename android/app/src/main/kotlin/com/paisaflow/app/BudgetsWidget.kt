package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Budgets · 4×2. The three budgets closest to their limit. The app does
 * the sorting and the wording; the widget only places the rows.
 *
 * Each row carries one note and one bar per tone, and shows the tone that
 * applies. A widget cannot be handed a colour that survives the phone
 * switching to dark while the app is closed — but a layout can, so the
 * colours live there and the widget only chooses between them.
 */
class BudgetsWidget : HomeWidgetProvider() {

    private val rows = intArrayOf(R.id.row0, R.id.row1, R.id.row2)
    private val names = intArrayOf(R.id.name0, R.id.name1, R.id.name2)
    private val notes = arrayOf(
        intArrayOf(R.id.note0_in, R.id.note0_warn, R.id.note0_out),
        intArrayOf(R.id.note1_in, R.id.note1_warn, R.id.note1_out),
        intArrayOf(R.id.note2_in, R.id.note2_warn, R.id.note2_out),
    )
    private val bars = arrayOf(
        intArrayOf(R.id.bar0_in, R.id.bar0_warn, R.id.bar0_out),
        intArrayOf(R.id.bar1_in, R.id.bar1_warn, R.id.bar1_out),
        intArrayOf(R.id.bar2_in, R.id.bar2_warn, R.id.bar2_out),
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val hidden = context.widgetHidden(id)
            val shown = widgetData.number("budgets_n")
            val views = RemoteViews(context.packageName, R.layout.widget_budgets).apply {
                setTextViewText(R.id.title, widgetData.text("budgets_title", "Budgets"))
                setTextViewText(R.id.count, widgetData.text("budgets_count"))
                setViewVisibility(R.id.empty, if (shown == 0) View.VISIBLE else View.GONE)
                setTextViewText(R.id.empty, widgetData.text("budgets_empty_title"))

                for (i in rows.indices) {
                    val filled = i < shown
                    setViewVisibility(rows[i], if (filled) View.VISIBLE else View.GONE)
                    if (!filled) continue
                    setTextViewText(names[i], widgetData.text("budget_${i}_name"))
                    val pick = when (widgetData.text("budget_${i}_tone", "in")) {
                        "out" -> 2
                        "warn" -> 1
                        else -> 0
                    }
                    val note = widgetData.text("budget_${i}_note").masked(hidden)
                    val percent = widgetData.number("budget_${i}_pct")
                    for (tone in 0..2) {
                        val on = tone == pick
                        setViewVisibility(notes[i][tone], if (on) View.VISIBLE else View.GONE)
                        setViewVisibility(bars[i][tone], if (on) View.VISIBLE else View.GONE)
                        if (!on) continue
                        setTextViewText(notes[i][tone], note)
                        setProgressBar(bars[i][tone], 100, percent, false)
                    }
                }
                openOnTap(context, R.id.root, "budgets")
            }
            views.show(appWidgetManager, id)
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach(context::forgetWidget)
        super.onDeleted(context, appWidgetIds)
    }
}
