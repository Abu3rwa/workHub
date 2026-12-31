package com.teachhope.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone

/** Medium widget: the class on now or next, and today's classes to tick. */
open class NextClassWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        WidgetLogic.refreshAll(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            WidgetLogic.ACTION_TICK -> {
                val id = intent.getStringExtra(WidgetLogic.EXTRA_CLASS_ID) ?: return
                WidgetLogic.toggleTick(context, id)
                WidgetLogic.refreshAll(context)
            }
            WidgetLogic.ACTION_REFRESH,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_DATE_CHANGED -> WidgetLogic.refreshAll(context)
        }
    }
}

/** Large widget: the same, plus one idea that changes every hour. */
class NextClassWidgetLarge : NextClassWidget()

object WidgetLogic {
    const val ACTION_REFRESH = "com.teachhope.app.WIDGET_REFRESH"
    const val ACTION_TICK = "com.teachhope.app.WIDGET_TICK"
    const val EXTRA_CLASS_ID = "class_id"
    const val EXTRA_OPEN = "teachhope_open"

    private const val PREFS = "teachhope_widget"
    private const val KEY_DATA = "data"

    // The app's own saved data (shared_preferences adds the "flutter." prefix).
    private const val APP_PREFS = "FlutterSharedPreferences"
    private const val APP_KEY = "flutter.teachhope.data"

    private val DAY_NAMES = arrayOf(
        "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday",
    )

    data class Slot(
        val day: Int,
        val start: Int,
        val end: Int,
        val period: Int,
        val id: String,
        val name: String,
    )

    data class Idea(val number: Int, val title: String, val tryLine: String, val why: String)

    /** Saves what the app sent (see lib/services/home_widget.dart). */
    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY_DATA, json).apply()
        refreshAll(context)
    }

    private fun sent(context: Context): JSONObject {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_DATA, null) ?: return JSONObject()
        return try {
            JSONObject(raw)
        } catch (e: Exception) {
            JSONObject()
        }
    }

    private fun slots(data: JSONObject): List<Slot> {
        val week = data.optJSONArray("week") ?: return emptyList()
        val out = ArrayList<Slot>()
        for (i in 0 until week.length()) {
            val o = week.optJSONObject(i) ?: continue
            out.add(
                Slot(
                    o.optInt("d"),
                    o.optInt("s"),
                    o.optInt("e"),
                    o.optInt("p"),
                    o.optString("id"),
                    o.optString("n"),
                ),
            )
        }
        return out
    }

    private fun ideas(data: JSONObject): List<Idea> {
        val list = data.optJSONArray("ideas") ?: return emptyList()
        val out = ArrayList<Idea>()
        for (i in 0 until list.length()) {
            val o = list.optJSONObject(i) ?: continue
            out.add(Idea(o.optInt("n"), o.optString("t"), o.optString("y"), o.optString("w")))
        }
        return out
    }

    /** Monday = 1 ... Sunday = 7, as in Dart's DateTime.weekday. */
    private fun isoDay(now: Calendar): Int = (now.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1

    private fun dateKey(now: Calendar): String = "%04d-%02d-%02d".format(
        now.get(Calendar.YEAR),
        now.get(Calendar.MONTH) + 1,
        now.get(Calendar.DAY_OF_MONTH),
    )

    private fun hm(minutes: Int): String = "%02d:%02d".format(minutes / 60, minutes % 60)

    private fun at(now: Calendar, daysAhead: Int, minutes: Int): Long {
        val c = now.clone() as Calendar
        c.add(Calendar.DAY_OF_YEAR, daysAhead)
        c.set(Calendar.HOUR_OF_DAY, minutes / 60)
        c.set(Calendar.MINUTE, minutes % 60)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return c.timeInMillis
    }

    /** The idea for this hour: the same rule as ideaForHour in Dart. */
    private fun ideaForHour(list: List<Idea>, now: Calendar): Idea? {
        if (list.isEmpty()) return null
        val utc = Calendar.getInstance(TimeZone.getTimeZone("UTC"))
        utc.clear()
        utc.set(
            now.get(Calendar.YEAR),
            now.get(Calendar.MONTH),
            now.get(Calendar.DAY_OF_MONTH),
            now.get(Calendar.HOUR_OF_DAY),
            0,
            0,
        )
        val hours = utc.timeInMillis / 3_600_000L
        return list[(hours % list.size).toInt()]
    }

    // ------------------------------------------------------------ ticks

    private fun ticksToday(context: Context, key: String): Set<String> {
        val raw = context.getSharedPreferences(APP_PREFS, Context.MODE_PRIVATE)
            .getString(APP_KEY, null) ?: return emptySet()
        return try {
            val day = JSONObject(raw).optJSONObject("ticks")?.optJSONArray(key)
                ?: return emptySet()
            (0 until day.length()).map { day.optString(it) }.toSet()
        } catch (e: Exception) {
            emptySet()
        }
    }

    /** Ticks or unticks a class today, in the app's own saved data. */
    fun toggleTick(context: Context, classId: String) {
        val prefs = context.getSharedPreferences(APP_PREFS, Context.MODE_PRIVATE)
        val raw = prefs.getString(APP_KEY, null) ?: return
        try {
            val data = JSONObject(raw)
            val ticks = data.optJSONObject("ticks") ?: JSONObject().also { data.put("ticks", it) }
            val key = dateKey(Calendar.getInstance())
            val old = ticks.optJSONArray(key) ?: JSONArray()
            val ids = (0 until old.length()).map { old.optString(it) }.toMutableList()
            if (!ids.remove(classId)) ids.add(classId)
            ids.sort()
            ticks.put(key, JSONArray(ids))
            prefs.edit().putString(APP_KEY, data.toString()).commit()
        } catch (e: Exception) {
            // Unreadable data: leave it for the app, which keeps a copy.
        }
    }

    // ------------------------------------------------------------ drawing

    data class Header(val kicker: String, val name: String, val detail: String, val changeAt: Long?)

    private fun header(slots: List<Slot>, now: Calendar): Header {
        if (slots.isEmpty()) return Header("No classes", "Free", "Add a class in TeachHope", null)
        val today = isoDay(now)
        val minute = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
        val on = slots.filter { it.day == today && it.start <= minute && minute < it.end }
            .minByOrNull { it.start }
        if (on != null) {
            return Header(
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
                0 -> Header("Next, at ${hm(next.start)}", next.name, detail, at(now, 0, next.start))
                1 -> Header("Next: Tomorrow ${hm(next.start)}", next.name, detail, at(now, 1, 0))
                else -> Header(
                    "Next: ${DAY_NAMES[day - 1]} ${hm(next.start)}",
                    next.name,
                    detail,
                    at(now, 1, 0),
                )
            }
        }
        return Header("No classes", "Free", "Add a class in TeachHope", null)
    }

    private fun openIntent(context: Context, what: String, code: Int): PendingIntent {
        val open = Intent(context, MainActivity::class.java)
            .setAction("com.teachhope.app.OPEN_$code")
            .putExtra(EXTRA_OPEN, what)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            code,
            open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun tickIntent(context: Context, provider: Class<*>, classId: String, code: Int): PendingIntent {
        val tick = Intent(context, provider)
            .setAction(ACTION_TICK)
            .putExtra(EXTRA_CLASS_ID, classId)
        return PendingIntent.getBroadcast(
            context,
            code,
            tick,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun build(
        context: Context,
        provider: Class<*>,
        large: Boolean,
        data: JSONObject,
        now: Calendar,
    ): Pair<RemoteViews, Long?> {
        val all = slots(data)
        val head = header(all, now)
        val today = all.filter { it.day == isoDay(now) }.sortedBy { it.start }
        val ticks = ticksToday(context, dateKey(now))
        val views = RemoteViews(context.packageName, R.layout.widget_next_class)

        views.setTextViewText(R.id.widget_kicker, head.kicker)
        views.setTextViewText(R.id.widget_name, head.name)
        views.setTextViewText(R.id.widget_detail, head.detail)
        views.setOnClickPendingIntent(R.id.widget_header, openIntent(context, "today", 1))

        val done = today.count { ticks.contains(it.id) }
        views.setTextViewText(
            R.id.widget_count,
            if (today.isEmpty()) "" else "$done of ${today.size} done",
        )

        views.removeAllViews(R.id.widget_rows)
        val idea = ideaForHour(ideas(data), now)
        val dayOff = today.isEmpty()
        if (!dayOff) {
            val limit = if (large) 8 else 3
            today.take(limit).forEachIndexed { i, slot ->
                val row = RemoteViews(context.packageName, R.layout.widget_row)
                val isDone = ticks.contains(slot.id)
                row.setTextViewText(R.id.row_name, slot.name)
                row.setTextViewText(R.id.row_time, hm(slot.start))
                row.setTextViewText(R.id.row_tick, if (isDone) "✓" else "")
                row.setInt(
                    R.id.row_tick,
                    "setBackgroundResource",
                    if (isDone) R.drawable.widget_tick_on else R.drawable.widget_tick_off,
                )
                row.setContentDescription(
                    R.id.row_tick,
                    if (isDone) "${slot.name} done. Tap to undo" else "Mark ${slot.name} done",
                )
                row.setOnClickPendingIntent(R.id.row_tick, tickIntent(context, provider, slot.id, 100 + i))
                row.setOnClickPendingIntent(R.id.row_label, openIntent(context, "today", 1))
                views.addView(R.id.widget_rows, row)
            }
            if (today.size > limit) {
                val more = RemoteViews(context.packageName, R.layout.widget_more)
                more.setTextViewText(R.id.more_text, "+${today.size - limit} more")
                views.addView(R.id.widget_rows, more)
            }
        }
        views.setViewVisibility(R.id.widget_rows, if (dayOff) View.GONE else View.VISIBLE)

        // The idea: on a large widget always, and on any widget on a day off,
        // where it shows its finding in place of the class list.
        if (idea != null && (large || dayOff)) {
            views.setViewVisibility(R.id.widget_idea, View.VISIBLE)
            views.setTextViewText(R.id.idea_title, idea.title)
            views.setTextViewText(R.id.idea_text, if (dayOff) idea.why else idea.tryLine)
            views.setOnClickPendingIntent(
                R.id.widget_idea,
                openIntent(context, "idea:${idea.number}", 2),
            )
        } else {
            views.setViewVisibility(R.id.widget_idea, View.GONE)
        }

        // Refresh at the next bell, at the next hour (new idea), or at midnight.
        val nextHour = (now.clone() as Calendar).apply {
            add(Calendar.HOUR_OF_DAY, 1)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        val change = listOfNotNull(head.changeAt, nextHour, at(now, 1, 0)).minOrNull()
        return Pair(views, change)
    }

    fun refreshAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val data = sent(context)
        val now = Calendar.getInstance()
        var change: Long? = null
        for ((provider, large) in listOf(
            NextClassWidget::class.java to false,
            NextClassWidgetLarge::class.java to true,
        )) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) continue
            val (views, at) = build(context, provider, large, data, now)
            for (id in ids) manager.updateAppWidget(id, views)
            if (at != null && (change == null || at < change)) change = at
        }
        schedule(context, change)
    }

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
        if (changeAt != null) alarms.set(AlarmManager.RTC, changeAt + 5_000, pending)
    }
}
