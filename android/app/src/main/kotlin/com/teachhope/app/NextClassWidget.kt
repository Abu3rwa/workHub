package com.teachhope.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import java.util.Calendar

/**
 * Home screen widget: the class on now, or the next class.
 *
 * The app sends the week's classes with [save] whenever the timetable
 * changes. The widget works out the next class itself, and sets an alarm
 * to refresh at the next class start or end, so it stays right without the
 * app running.
 */
class NextClassWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        refreshAll(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_REFRESH,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> refreshAll(context)
        }
    }

    data class Slot(val day: Int, val start: Int, val end: Int, val period: Int, val name: String)

    data class Shown(val kicker: String, val name: String, val detail: String, val changeAt: Long?)

    companion object {
        private const val PREFS = "teachhope_widget"
        private const val KEY_WEEK = "week"
        const val ACTION_REFRESH = "com.teachhope.app.WIDGET_REFRESH"
        private val DAY_NAMES = arrayOf(
            "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday",
        )

        /** Saves the week (one class per line: day|start|end|period|name). */
        fun save(context: Context, week: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().putString(KEY_WEEK, week).apply()
            refreshAll(context)
        }

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, NextClassWidget::class.java))
            if (ids.isEmpty()) return
            val shown = compute(load(context), Calendar.getInstance())
            val views = build(context, shown)
            for (id in ids) manager.updateAppWidget(id, views)
            schedule(context, shown.changeAt)
        }

        private fun load(context: Context): List<Slot> {
            val week = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getString(KEY_WEEK, "") ?: ""
            return week.lines().mapNotNull { line ->
                val parts = line.split("|", limit = 5)
                if (parts.size < 5) return@mapNotNull null
                val day = parts[0].toIntOrNull() ?: return@mapNotNull null
                val start = parts[1].toIntOrNull() ?: return@mapNotNull null
                val end = parts[2].toIntOrNull() ?: return@mapNotNull null
                val period = parts[3].toIntOrNull() ?: 0
                Slot(day, start, end, period, parts[4])
            }
        }

        private fun hm(minutes: Int): String = "%02d:%02d".format(minutes / 60, minutes % 60)

        /** Monday = 1 ... Sunday = 7, as in Dart's DateTime.weekday. */
        private fun isoDay(now: Calendar): Int = (now.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1

        private fun at(now: Calendar, daysAhead: Int, minutes: Int): Long {
            val c = now.clone() as Calendar
            c.add(Calendar.DAY_OF_YEAR, daysAhead)
            c.set(Calendar.HOUR_OF_DAY, minutes / 60)
            c.set(Calendar.MINUTE, minutes % 60)
            c.set(Calendar.SECOND, 0)
            c.set(Calendar.MILLISECOND, 0)
            return c.timeInMillis
        }

        fun compute(slots: List<Slot>, now: Calendar): Shown {
            if (slots.isEmpty()) {
                return Shown("No classes", "Free", "Add a class in TeachHope", null)
            }
            val today = isoDay(now)
            val minute = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
            val on = slots.filter { it.day == today && it.start <= minute && minute < it.end }
                .minByOrNull { it.start }
            if (on != null) {
                return Shown(
                    "Now, ends ${hm(on.end)}",
                    on.name,
                    "Period ${on.period}, ${hm(on.start)} – ${hm(on.end)}",
                    at(now, 0, on.end),
                )
            }
            for (ahead in 0..7) {
                val day = (today - 1 + ahead) % 7 + 1
                val next = slots.filter { it.day == day && (ahead > 0 || it.start > minute) }
                    .minByOrNull { it.start } ?: continue
                val detail = "Period ${next.period}, ${hm(next.start)} – ${hm(next.end)}"
                return when (ahead) {
                    0 -> Shown("Next, at ${hm(next.start)}", next.name, detail, at(now, 0, next.start))
                    1 -> Shown("Next: Tomorrow ${hm(next.start)}", next.name, detail, at(now, 1, 0))
                    else -> Shown(
                        "Next: ${DAY_NAMES[day - 1]} ${hm(next.start)}",
                        next.name,
                        detail,
                        at(now, 1, 0),
                    )
                }
            }
            return Shown("No classes", "Free", "Add a class in TeachHope", null)
        }

        private fun build(context: Context, shown: Shown): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.next_class_widget)
            views.setTextViewText(R.id.widget_kicker, shown.kicker)
            views.setTextViewText(R.id.widget_name, shown.name)
            views.setTextViewText(R.id.widget_detail, shown.detail)
            val open = Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            views.setOnClickPendingIntent(
                R.id.widget_root,
                PendingIntent.getActivity(
                    context,
                    0,
                    open,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
            return views
        }

        /** Refreshes again when the shown class starts or ends (or at midnight). */
        private fun schedule(context: Context, changeAt: Long?) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, NextClassWidget::class.java).setAction(ACTION_REFRESH)
            val pending = PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            alarms.cancel(pending)
            if (changeAt != null) {
                alarms.set(AlarmManager.RTC, changeAt + 5_000, pending)
            }
        }
    }
}
