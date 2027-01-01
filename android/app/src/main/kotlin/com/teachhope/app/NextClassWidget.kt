package com.teachhope.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import kotlin.math.ceil

/** Medium widget: the class on now or next, and today's classes to tick. */
open class NextClassWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        WidgetLogic.refreshAll(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) {
        // Resized: the large widget fits its list to the new height.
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

/** Large widget, always dark: the same, plus one idea that changes every hour. */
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

    /** The class on now ([isOn]) or next, which is [ahead] days from today. */
    data class Current(val slot: Slot, val isOn: Boolean, val ahead: Int)

    private fun minuteOfDay(now: Calendar): Int =
        now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)

    private fun current(slots: List<Slot>, now: Calendar): Current? {
        val today = isoDay(now)
        val minute = minuteOfDay(now)
        slots.filter { it.day == today && it.start <= minute && minute < it.end }
            .minByOrNull { it.start }
            ?.let { return Current(it, true, 0) }
        for (ahead in 0..7) {
            val day = (today - 1 + ahead) % 7 + 1
            slots.filter { it.day == day && (ahead > 0 || it.start > minute) }
                .minByOrNull { it.start }
                ?.let { return Current(it, false, ahead) }
        }
        return null
    }

    /** When the class on now or next stops being right. */
    private fun changeAt(current: Current?, now: Calendar): Long? = when {
        current == null -> null
        current.isOn -> at(now, 0, current.slot.end)
        current.ahead == 0 -> at(now, 0, current.slot.start)
        else -> at(now, 1, 0)
    }

    /** "08:30", "Tomorrow 08:30" or "Sunday 08:30". */
    private fun nextTime(current: Current): String = when (current.ahead) {
        0 -> hm(current.slot.start)
        1 -> "Tomorrow ${hm(current.slot.start)}"
        else -> "${DAY_NAMES[current.slot.day - 1]} ${hm(current.slot.start)}"
    }

    private fun periodAndTimes(slot: Slot): String =
        "Period ${slot.period}, ${hm(slot.start)} – ${hm(slot.end)}"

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

    private fun buildMedium(context: Context, data: JSONObject, now: Calendar): RemoteViews {
        val all = slots(data)
        val current = current(all, now)
        val today = all.filter { it.day == isoDay(now) }.sortedBy { it.start }
        val ticks = ticksToday(context, dateKey(now))
        val views = RemoteViews(context.packageName, R.layout.widget_next_class)

        views.setTextViewText(
            R.id.widget_kicker,
            when {
                current == null -> "No classes"
                current.isOn -> "Now, ends ${hm(current.slot.end)}"
                current.ahead == 0 -> "Next, at ${nextTime(current)}"
                else -> "Next: ${nextTime(current)}"
            },
        )
        views.setTextViewText(R.id.widget_name, current?.slot?.name ?: "Free")
        views.setTextViewText(
            R.id.widget_detail,
            current?.let { periodAndTimes(it.slot) } ?: "Add a class in TeachHope",
        )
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
            val limit = 3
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
                row.setOnClickPendingIntent(R.id.row_tick, tickIntent(context, NextClassWidget::class.java, slot.id, 100 + i))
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

        // The idea: on a day off, with its finding, in place of the class list.
        if (idea != null && dayOff) {
            views.setViewVisibility(R.id.widget_idea, View.VISIBLE)
            views.setTextViewText(R.id.idea_title, idea.title)
            views.setTextViewText(R.id.idea_text, idea.why)
            views.setOnClickPendingIntent(
                R.id.widget_idea,
                openIntent(context, "idea:${idea.number}", 2),
            )
        } else {
            views.setViewVisibility(R.id.widget_idea, View.GONE)
        }

        return views
    }

    // ------------------------------------------------------------ large

    /** What fits on the large widget. Heights are in dp. */
    data class Fit(
        val small: Boolean,
        val rowHeight: Int,
        val rows: Int,
        val showIdea: Boolean,
        val titleLines: Int,
        val textLines: Int,
    )

    private const val MIN_ROW = 32
    private const val MAX_ROW = 44
    private const val ROW_GAP = 4

    /** About how many lines [text] takes at [sp] in [width] dp. */
    private fun linesFor(text: String, sp: Float, width: Float): Int =
        ceil(text.length * sp * 0.56f / width.coerceAtLeast(60f)).toInt().coerceAtLeast(1)

    /**
     * Chooses what the large widget shows in [width] x [height] dp. Every class
     * comes first: the rows get lower, then the idea gets shorter, and only
     * then are classes left out. [scale] is the phone's font size setting.
     */
    fun fit(
        width: Int,
        height: Int,
        scale: Float,
        classes: Int,
        hasBar: Boolean,
        title: String?,
        text: String,
        maxTextLines: Int,
    ): Fit {
        fun line(sp: Int) = sp * 1.2f * scale
        fun header(small: Boolean): Float =
            (if (small) 28 else 36) + // card padding
                (line(12) + 10) +
                (if (small) 6 + line(24) else 10 + line(30)) +
                (3 + line(13)) +
                (if (hasBar) 19 else 0) +
                8 // above the list

        fun ideaHeight(small: Boolean, titleLines: Int, textLines: Int): Float =
            12 + (if (small) 20 else 28) + line(12) + 4 + titleLines * line(16) +
                (if (textLines > 0) 4 + textLines * line(13) else 0f)

        val inner = width - 64f
        val titleLines = if (title == null) 0 else linesFor(title, 16 * scale, inner).coerceAtMost(2)
        val textLines = linesFor(text, 13 * scale, inner).coerceAtMost(maxTextLines)

        fun rowSpace(small: Boolean, idea: Float): Int =
            if (classes == 0) MAX_ROW
            else ((height - header(small) - idea) / classes - ROW_GAP).toInt()

        fun fitAll(small: Boolean, minRow: Int, titles: Int, texts: Int): Fit? {
            val idea = if (title == null) 0f else ideaHeight(small, titles, texts)
            if (height < header(small) + idea) return null
            val row = rowSpace(small, idea)
            if (row < minRow) return null
            return Fit(small, row.coerceAtMost(MAX_ROW), classes, title != null, titles, texts)
        }

        fitAll(false, 38, titleLines, textLines)?.let { return it }
        for (texts in textLines downTo 0) {
            fitAll(true, MIN_ROW, titleLines, texts)?.let { return it }
        }
        fitAll(true, MIN_ROW, 1, 0)?.let { return it }

        // Too low for every class: leave some out, with a "+2 more" line.
        val more = 4 + line(13)
        for (showIdea in listOf(title != null, false)) {
            val idea = if (showIdea) ideaHeight(true, 1, 0) else 0f
            val rows = ((height - header(true) - idea - more) / (MIN_ROW + ROW_GAP)).toInt()
            if (rows >= 2 || !showIdea) {
                return Fit(true, MIN_ROW, rows.coerceIn(0, classes), showIdea, 1, 0)
            }
        }
        error("not reached")
    }

    private fun dp(context: Context, value: Int): Int =
        (value * context.resources.displayMetrics.density).toInt()

    /** The widget's width and height now, in dp. */
    private fun sizeOf(context: Context, options: Bundle): Pair<Int, Int> {
        val portrait =
            context.resources.configuration.orientation != Configuration.ORIENTATION_LANDSCAPE
        val width = options.getInt(
            if (portrait) {
                AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH
            } else {
                AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH
            },
        )
        val height = options.getInt(
            if (portrait) {
                AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT
            } else {
                AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT
            },
        )
        // Some launchers don't say. Then use a small 4 x 4 widget.
        return Pair(if (width > 0) width else 300, if (height > 0) height else 360)
    }

    fun buildLarge(
        context: Context,
        data: JSONObject,
        now: Calendar,
        width: Int,
        height: Int,
    ): RemoteViews {
        val all = slots(data)
        val current = current(all, now)
        val today = all.filter { it.day == isoDay(now) }.sortedBy { it.start }
        val ticks = ticksToday(context, dateKey(now))
        val idea = ideaForHour(ideas(data), now)
        val dayOff = today.isEmpty()
        val on = current?.takeIf { it.isOn }?.slot
        // On a day off there is room for the finding in place of the classes.
        val ideaText = if (dayOff) idea?.why.orEmpty() else idea?.tryLine.orEmpty()
        val fit = fit(
            width,
            height,
            context.resources.configuration.fontScale,
            today.size,
            on != null,
            idea?.title,
            ideaText,
            if (dayOff) 8 else 2,
        )

        val views = RemoteViews(context.packageName, R.layout.widget_large)
        val pad = dp(context, if (fit.small) 14 else 18)
        views.setViewPadding(R.id.widget_root, pad, pad, pad, pad)
        views.setTextViewTextSize(
            R.id.widget_name,
            TypedValue.COMPLEX_UNIT_SP,
            if (fit.small) 24f else 30f,
        )
        views.setViewPadding(R.id.widget_name, 0, dp(context, if (fit.small) 6 else 10), 0, 0)

        views.setTextViewText(
            R.id.widget_kicker,
            when {
                current == null -> "NO CLASSES"
                current.isOn -> "NOW"
                else -> "NEXT ${nextTime(current).uppercase(Locale.ROOT)}"
            },
        )
        views.setTextViewText(R.id.widget_name, current?.slot?.name ?: "Free")
        views.setTextViewText(
            R.id.widget_detail,
            when {
                current == null -> "Add a class in TeachHope"
                on != null -> "Period ${on.period}, ends ${hm(on.end)}"
                else -> periodAndTimes(current.slot)
            },
        )
        if (on != null) {
            val minute = minuteOfDay(now)
            views.setTextViewText(R.id.widget_left, "${on.end - minute} min left")
            views.setProgressBar(R.id.widget_bar, on.end - on.start, minute - on.start, false)
        }
        val onlyNow = if (on != null) View.VISIBLE else View.GONE
        views.setViewVisibility(R.id.widget_left, onlyNow)
        views.setViewVisibility(R.id.widget_bar, onlyNow)
        views.setOnClickPendingIntent(R.id.widget_header, openIntent(context, "today", 1))

        val done = today.count { ticks.contains(it.id) }
        views.setTextViewText(
            R.id.widget_count,
            if (dayOff) "" else "$done of ${today.size} done",
        )

        views.removeAllViews(R.id.widget_rows)
        // When some classes don't fit, keep the one on now or next in view.
        val marked = today.indexOfFirst { current?.ahead == 0 && it.id == current.slot.id }
        val first = marked.coerceIn(0, today.size - fit.rows)
        val tickPad = dp(context, (fit.rowHeight - 24) / 2)
        for (i in first until first + fit.rows) {
            val slot = today[i]
            val isDone = ticks.contains(slot.id)
            val row = RemoteViews(context.packageName, R.layout.widget_large_row)
            if (i == marked) {
                row.setInt(R.id.row_box, "setBackgroundResource", R.drawable.widget_large_row_on)
            }
            row.setViewPadding(R.id.row_tick_area, dp(context, 12), tickPad, dp(context, 11), tickPad)
            row.setTextViewText(R.id.row_name, slot.name)
            row.setTextViewText(R.id.row_time, hm(slot.start))
            row.setTextViewText(R.id.row_tick, if (isDone) "✓" else "")
            if (isDone) {
                row.setInt(R.id.row_tick, "setBackgroundResource", R.drawable.widget_large_tick_on)
                row.setTextColor(R.id.row_name, context.getColor(R.color.widget_large_muted))
            }
            row.setContentDescription(
                R.id.row_tick_area,
                if (isDone) "${slot.name} done. Tap to undo" else "Mark ${slot.name} done",
            )
            row.setOnClickPendingIntent(
                R.id.row_tick_area,
                tickIntent(context, NextClassWidgetLarge::class.java, slot.id, 100 + i),
            )
            row.setOnClickPendingIntent(R.id.row_label, openIntent(context, "today", 1))
            views.addView(R.id.widget_rows, row)
        }
        if (today.size > fit.rows) {
            val more = RemoteViews(context.packageName, R.layout.widget_large_more)
            more.setTextViewText(R.id.more_text, "+${today.size - fit.rows} more")
            views.addView(R.id.widget_rows, more)
        }

        if (idea != null && fit.showIdea) {
            val ideaPad = dp(context, if (fit.small) 10 else 14)
            views.setViewVisibility(R.id.widget_idea, View.VISIBLE)
            views.setViewPadding(R.id.widget_idea, ideaPad, ideaPad, ideaPad, ideaPad)
            views.setTextViewText(R.id.idea_title, idea.title)
            views.setInt(R.id.idea_title, "setMaxLines", fit.titleLines)
            views.setTextViewText(R.id.idea_text, ideaText)
            views.setInt(R.id.idea_text, "setMaxLines", fit.textLines.coerceAtLeast(1))
            views.setViewVisibility(
                R.id.idea_text,
                if (fit.textLines > 0) View.VISIBLE else View.GONE,
            )
            views.setOnClickPendingIntent(
                R.id.widget_idea,
                openIntent(context, "idea:${idea.number}", 2),
            )
        } else {
            views.setViewVisibility(R.id.widget_idea, View.GONE)
        }
        return views
    }

    // ------------------------------------------------------------ refreshing

    fun refreshAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val medium = manager.getAppWidgetIds(ComponentName(context, NextClassWidget::class.java))
        val large = manager.getAppWidgetIds(ComponentName(context, NextClassWidgetLarge::class.java))
        if (medium.isEmpty() && large.isEmpty()) {
            schedule(context, null)
            return
        }
        val data = sent(context)
        val now = Calendar.getInstance()
        if (medium.isNotEmpty()) {
            val views = buildMedium(context, data, now)
            for (id in medium) manager.updateAppWidget(id, views)
        }
        for (id in large) {
            val (width, height) = sizeOf(context, manager.getAppWidgetOptions(id))
            manager.updateAppWidget(id, buildLarge(context, data, now, width, height))
        }
        schedule(context, nextRefresh(slots(data), now, large.isNotEmpty()))
    }

    /**
     * The next bell, the next hour (new idea) or midnight. While a class is on,
     * the large widget also counts the minutes, so it refreshes every minute.
     */
    fun nextRefresh(slots: List<Slot>, now: Calendar, large: Boolean): Long {
        val current = current(slots, now)
        fun next(field: Int): Long = (now.clone() as Calendar).apply {
            add(field, 1)
            if (field == Calendar.HOUR_OF_DAY) set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        return listOfNotNull(
            changeAt(current, now),
            next(Calendar.HOUR_OF_DAY),
            at(now, 1, 0),
            if (large && current?.isOn == true) next(Calendar.MINUTE) else null,
        ).min()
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
        if (changeAt == null) return
        // RTC never wakes a sleeping phone: a late refresh runs when it wakes.
        // Exact, because Android may hold other alarms back for many minutes.
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()
        if (exact) {
            alarms.setExact(AlarmManager.RTC, changeAt + 500, pending)
        } else {
            alarms.set(AlarmManager.RTC, changeAt + 500, pending)
        }
    }
}
