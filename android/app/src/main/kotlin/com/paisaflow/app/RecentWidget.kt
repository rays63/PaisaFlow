package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Recent · 4×3. The last four entries and a way to add another.
 *
 * Four fixed rows rather than a list: a list in a widget needs a service
 * and an adapter of its own, and four rows is what there is room for.
 * Resized down to two rows high, the last two rows step aside.
 */
class RecentWidget : HomeWidgetProvider() {

    private companion object {
        /** Rows the layout holds. */
        const val ROWS = 4

        /** A row and the hairline under it, in dp, as the layout sets them. */
        const val ROW_HEIGHT = 54

        /** Header and padding above and below the rows, in dp. */
        const val CHROME = 74
    }

    private val rows = intArrayOf(R.id.row0, R.id.row1, R.id.row2, R.id.row3)
    private val lines = intArrayOf(R.id.line1, R.id.line2, R.id.line3)
    private val icons = intArrayOf(R.id.icon0, R.id.icon1, R.id.icon2, R.id.icon3)
    private val titles = intArrayOf(R.id.title0, R.id.title1, R.id.title2, R.id.title3)
    private val subs = intArrayOf(R.id.sub0, R.id.sub1, R.id.sub2, R.id.sub3)
    private val amounts = arrayOf(
        intArrayOf(R.id.amount0_in, R.id.amount0_out, R.id.amount0_move),
        intArrayOf(R.id.amount1_in, R.id.amount1_out, R.id.amount1_move),
        intArrayOf(R.id.amount2_in, R.id.amount2_out, R.id.amount2_move),
        intArrayOf(R.id.amount3_in, R.id.amount3_out, R.id.amount3_move),
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            draw(context, appWidgetManager, id, widgetData)
        }
    }

    /** Redraws one widget when it is resized, so the rows match its height. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        draw(context, appWidgetManager, appWidgetId, context.homeWidgetData())
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
    }

    private fun draw(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        widgetData: SharedPreferences,
    ) {
        val hidden = context.widgetHidden(id)
        val have = widgetData.number("recent_n")
        val shown = minOf(have, roomFor(context, manager, id))

        val views = RemoteViews(context.packageName, R.layout.widget_recent).apply {
            setTextViewText(R.id.title, widgetData.text("recent_title", "Recent"))
            setTextViewText(R.id.sub, widgetData.text("recent_sub"))
            setContentDescription(R.id.add, widgetData.text("recent_add", "Add an entry"))
            setViewVisibility(R.id.empty, if (have == 0) View.VISIBLE else View.GONE)
            setViewVisibility(R.id.rows, if (have == 0) View.GONE else View.VISIBLE)
            setTextViewText(R.id.empty_title, widgetData.text("recent_empty_title"))
            setTextViewText(R.id.empty_body, widgetData.text("recent_empty_body"))

            for (i in rows.indices) {
                val filled = i < shown
                setViewVisibility(rows[i], if (filled) View.VISIBLE else View.GONE)
                if (i > 0) {
                    setViewVisibility(lines[i - 1], if (filled) View.VISIBLE else View.GONE)
                }
                if (!filled) continue
                setTextViewText(titles[i], widgetData.text("recent_${i}_title"))
                setTextViewText(subs[i], widgetData.text("recent_${i}_sub"))
                val amount = widgetData.text("recent_${i}_amount").masked(hidden)
                val tone = widgetData.text("recent_${i}_tone", "out")
                val pick = when (tone) {
                    "in" -> 0
                    "move" -> 2
                    else -> 1
                }
                setImageViewResource(
                    icons[i],
                    when (tone) {
                        "in" -> R.drawable.ic_widget_arrow_in_toned
                        "move" -> R.drawable.ic_widget_arrow_move_toned
                        else -> R.drawable.ic_widget_arrow_out_toned
                    },
                )
                setInt(
                    icons[i],
                    "setBackgroundResource",
                    when (tone) {
                        "in" -> R.drawable.widget_tile_in
                        "move" -> R.drawable.widget_tile_move
                        else -> R.drawable.widget_tile_out
                    },
                )
                for (slot in 0..2) {
                    val on = slot == pick
                    setViewVisibility(amounts[i][slot], if (on) View.VISIBLE else View.GONE)
                    if (on) setTextViewText(amounts[i][slot], amount)
                }
            }
            openOnTap(context, R.id.root, "open")
            openOnTap(context, R.id.add, "add")
        }
        views.show(manager, id)
    }

    /**
     * How many rows the widget is tall enough for.
     *
     * The launcher reports two heights, one for each orientation: the
     * smaller is the landscape one, and reading that in portrait is how
     * a tall widget ends up drawing a single row. Which is which is
     * settled by asking the screen, not by taking the smaller.
     */
    private fun roomFor(context: Context, manager: AppWidgetManager, id: Int): Int {
        val options = manager.getAppWidgetOptions(id)
        val portrait = context.resources.configuration.orientation !=
            Configuration.ORIENTATION_LANDSCAPE
        val key = if (portrait) {
            AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT
        } else {
            AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT
        }
        val height = options.getInt(key, 0)
        // Nothing reported yet, as happens the moment one is placed: show
        // the lot, and onAppWidgetOptionsChanged trims it a breath later.
        if (height <= 0) return ROWS
        return ((height - CHROME) / ROW_HEIGHT).coerceIn(1, ROWS)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach(context::forgetWidget)
        super.onDeleted(context, appWidgetIds)
    }
}
