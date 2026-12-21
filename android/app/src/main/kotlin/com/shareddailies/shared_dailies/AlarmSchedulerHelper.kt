package com.shareddailies.shared_dailies

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONObject
import java.io.File

object AlarmSchedulerHelper {
    private const val PREFS_NAME = "shared_dailies_armed_alarms"

    fun resolveSafeVoiceClipFile(context: Context, rawPath: String?): File? {
        if (rawPath.isNullOrBlank()) return null
        return runCatching {
            val allowedRoot = File(context.cacheDir, "voice_clips").canonicalFile
            val target = File(rawPath).canonicalFile
            val prefix = allowedRoot.path + File.separator
            if (target.path.startsWith(prefix)) target else null
        }.getOrNull()
    }

    fun scheduleAndPersist(
        context: Context,
        id: Int,
        triggerAtMs: Long,
        dailyId: String,
        title: String,
        body: String,
        audioPath: String?,
    ) {
        val safeAudioPath = resolveSafeVoiceClipFile(context, audioPath)?.path
        persistRecord(context, id, triggerAtMs, dailyId, title, body, safeAudioPath)
        scheduleSystemAlarm(context, id, triggerAtMs, dailyId, title, body, safeAudioPath)
    }

    fun scheduleSystemAlarm(
        context: Context,
        id: Int,
        triggerAtMs: Long,
        dailyId: String,
        title: String,
        body: String,
        audioPath: String?,
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val receiverIntent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra(AlarmReceiver.EXTRA_DAILY_ID, dailyId)
            putExtra(AlarmReceiver.EXTRA_TITLE, title)
            putExtra(AlarmReceiver.EXTRA_BODY, body)
            putExtra(AlarmReceiver.EXTRA_AUDIO_PATH, audioPath)
            putExtra(AlarmReceiver.EXTRA_NOTIFICATION_ID, id)
        }
        val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val pendingIntent = PendingIntent.getBroadcast(context, id, receiverIntent, pendingFlags)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pendingIntent)
        } else {
            val showIntent = Intent(context, MainActivity::class.java).apply {
                putExtra(AlarmReceiver.EXTRA_DAILY_ID, dailyId)
            }
            val showPending = PendingIntent.getActivity(context, id, showIntent, pendingFlags)
            val clockInfo = AlarmManager.AlarmClockInfo(triggerAtMs, showPending)
            alarmManager.setAlarmClock(clockInfo, pendingIntent)
        }
    }

    fun cancelAndRemove(context: Context, id: Int) {
        removeRecord(context, id)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val receiverIntent = Intent(context, AlarmReceiver::class.java)
        val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val pendingIntent = PendingIntent.getBroadcast(context, id, receiverIntent, pendingFlags)
        alarmManager?.cancel(pendingIntent)
        pendingIntent.cancel()
    }

    fun removeRecord(context: Context, id: Int) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().remove(id.toString()).apply()
    }

    fun rescheduleAllFuture(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val nowMs = System.currentTimeMillis()
        val editor = prefs.edit()
        var mutated = false

        for ((key, value) in prefs.all) {
            val raw = value as? String ?: continue
            val id = key.toIntOrNull()
            val obj = runCatching { JSONObject(raw) }.getOrNull()
            if (id == null || obj == null) {
                editor.remove(key)
                mutated = true
                continue
            }
            val triggerAtMs = obj.optLong("triggerAtMs", 0L)
            if (triggerAtMs <= nowMs) {
                editor.remove(key)
                mutated = true
                continue
            }
            val dailyId = obj.optString("dailyId", "")
            if (dailyId.isBlank()) {
                editor.remove(key)
                mutated = true
                continue
            }
            val title = obj.optString("title", "Shared Daily Alarm")
            val body = obj.optString("body", "Scheduled Daily")
            val audioPath = if (obj.isNull("audioPath")) null else obj.optString("audioPath")
            scheduleSystemAlarm(context, id, triggerAtMs, dailyId, title, body, audioPath)
        }

        if (mutated) {
            editor.apply()
        }
    }

    private fun persistRecord(
        context: Context,
        id: Int,
        triggerAtMs: Long,
        dailyId: String,
        title: String,
        body: String,
        audioPath: String?,
    ) {
        val obj = JSONObject().apply {
            put("triggerAtMs", triggerAtMs)
            put("dailyId", dailyId)
            put("title", title)
            put("body", body)
            put("audioPath", audioPath)
        }
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putString(id.toString(), obj.toString()).apply()
    }
}
