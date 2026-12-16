package com.paisaflow.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * Shared ground for every Paisa Flow widget.
 *
 * The app writes already-worded strings into widget storage and the
 * widgets draw them. Nothing in here reads the ledger, opens a file or
 * touches the network: a widget only ever knows what the app last told it.
 */

/** Per-widget settings, kept apart from the figures the app writes. */
private const val CONFIG = "PaisaFlowWidgetConfig"

/** Where home_widget keeps what the app last wrote. */
private const val DATA = "HomeWidgetPreferences"

/**
 * The figures the app last wrote. Normally handed to a provider already,
 * but a widget redrawing itself — on a resize, say — has to ask.
 */
fun Context.homeWidgetData(): SharedPreferences =
    getSharedPreferences(DATA, Context.MODE_PRIVATE)

/** What a widget was set up to follow, e.g. an account or a goal id. */
const val KEY_SOURCE = "source"

/** Whether this widget hides its amounts until the eye is tapped. */
const val KEY_HIDDEN = "hidden"

fun Context.widgetConfig(): SharedPreferences =
    getSharedPreferences(CONFIG, Context.MODE_PRIVATE)

fun Context.widgetSource(id: Int, fallback: String): String =
    widgetConfig().getString("${KEY_SOURCE}_$id", null) ?: fallback

fun Context.widgetHidden(id: Int): Boolean =
    widgetConfig().getBoolean("${KEY_HIDDEN}_$id", false)

/** Forgets a widget's settings once it is off the home screen. */
fun Context.forgetWidget(id: Int) {
    widgetConfig().edit()
        .remove("${KEY_SOURCE}_$id")
        .remove("${KEY_HIDDEN}_$id")
        .apply()
}

private val DIGITS = Regex("\\d[\\d.,]*")

/**
 * Hides the figures in a line while keeping the words around them, so
 * `Rs 3,58,710` reads `Rs •••••` and `Rs 640 over` still says over.
 *
 * Every run of digits goes, not just the first: half a figure is worse
 * than none, and a target is as telling as a balance.
 */
fun String.masked(hide: Boolean): String =
    if (hide) DIGITS.replace(this) { "•••••" } else this

/** What the app last wrote under [key], or [fallback] before it ever ran. */
fun SharedPreferences.text(key: String, fallback: String = ""): String =
    getString(key, null) ?: fallback

fun SharedPreferences.number(key: String, fallback: Int = 0): Int =
    getString(key, null)?.toIntOrNull() ?: fallback

/** Opens the app at [route], e.g. `paisaflow://cash-out`. */
fun RemoteViews.openOnTap(context: Context, viewId: Int, route: String) {
    setOnClickPendingIntent(
        viewId,
        HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("paisaflow://$route"),
        ),
    )
}

/**
 * Hands a widget back to the launcher. Pulled out so every provider ends
 * the same way, whatever it drew.
 */
fun RemoteViews.show(manager: AppWidgetManager, id: Int) =
    manager.updateAppWidget(id, this)
