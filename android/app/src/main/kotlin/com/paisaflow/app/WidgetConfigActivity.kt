package com.paisaflow.app

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.widget.Button
import android.widget.CompoundButton
import android.widget.RadioButton
import android.widget.RadioGroup
import android.widget.Switch
import android.widget.TextView

/**
 * Setting up a Balance or Goal widget: which account or goal it follows,
 * and whether it starts with its amounts hidden.
 *
 * Its words come from the same storage the widgets read, so the screen is
 * in whatever language the app is in without an engine being started to
 * ask. Before the app has ever run there is nothing to choose between,
 * and the screen says so instead of offering an empty list.
 */
class WidgetConfigActivity : Activity() {

    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID
    private val values = mutableListOf<String>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Backing out without choosing leaves no widget behind.
        setResult(RESULT_CANCELED)

        widgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        setContentView(R.layout.widget_config)
        val data = homeWidgetData()
        val forGoal = isGoalWidget()

        // The widget's own name belongs in the title bar; the heading
        // under it says which widget without repeating the app's name.
        val heading = if (forGoal) {
            getString(R.string.widget_name_goal)
        } else {
            getString(R.string.widget_name_balance)
        }
        title = heading
        findViewById<TextView>(R.id.heading).text = heading
        findViewById<TextView>(R.id.pick_label).text =
            if (forGoal) data.text("widget_pick_goal", "Which goal")
            else data.text("widget_pick_account", "Show")
        findViewById<TextView>(R.id.hide_title).text =
            data.text("widget_hide_title", "Hide amounts")
        findViewById<TextView>(R.id.hide_body).text =
            data.text("widget_hide_body", "Show •••• until you tap the eye")
        findViewById<TextView>(R.id.theme_note).text = data.text("widget_theme_note")
        findViewById<TextView>(R.id.privacy).text = data.text(
            "widget_privacy_note",
            "Widgets read from this phone only. Nothing leaves your device.",
        )

        val choices = findViewById<RadioGroup>(R.id.choices)
        if (forGoal) {
            for (id in data.text("goal_ids").split(",").filter { it.isNotEmpty() }) {
                addChoice(choices, id, data.text("goal_${id}_name", id))
            }
        } else {
            addChoice(choices, "all", data.text("balance_all_title", "All accounts"))
            for (id in data.text("balance_ids").split(",").filter { it.isNotEmpty() }) {
                addChoice(choices, id, data.text("balance_${id}_title", id))
            }
        }
        if (values.isNotEmpty()) choices.check(0)

        val hide = findViewById<Switch>(R.id.hide)
        val add = findViewById<Button>(R.id.add)
        add.text = data.text("widget_add", "Add widget")
        add.setOnClickListener { save(choices, hide) }
    }

    private fun addChoice(group: RadioGroup, value: String, label: String) {
        val button = RadioButton(this).apply {
            id = values.size
            text = label
            textSize = 15f
            setPadding(paddingLeft, 22, paddingRight, 22)
        }
        values.add(value)
        group.addView(button)
    }

    private fun save(choices: RadioGroup, hide: CompoundButton) {
        val picked = choices.checkedRadioButtonId
        val source = values.getOrNull(picked) ?: "all"
        widgetConfig().edit()
            .putString("${KEY_SOURCE}_$widgetId", source)
            .putBoolean("${KEY_HIDDEN}_$widgetId", hide.isChecked)
            .apply()

        // Draw it once before handing it over, so it never appears blank.
        val manager = AppWidgetManager.getInstance(this)
        val provider = if (isGoalWidget()) GoalWidget() else BalanceWidget()
        provider.onUpdate(this, manager, intArrayOf(widgetId), homeWidgetData())

        setResult(
            RESULT_OK,
            Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
        )
        finish()
    }

    /** Which of the two widgets asked, worked out from the one being set up. */
    private fun isGoalWidget(): Boolean {
        val info = AppWidgetManager.getInstance(this).getAppWidgetInfo(widgetId)
        return info?.provider?.className == GoalWidget::class.java.name
    }
}
