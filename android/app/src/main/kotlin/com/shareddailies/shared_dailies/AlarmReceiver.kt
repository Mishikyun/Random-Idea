package com.shareddailies.shared_dailies

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.PowerManager
import androidx.core.app.NotificationCompat

class AlarmReceiver : BroadcastReceiver() {
    companion object {
        const val CHANNEL_ID = "shared_dailies_alarms"
        const val EXTRA_DAILY_ID = "alarm_daily_id"
        const val EXTRA_TITLE = "alarm_title"
        const val EXTRA_BODY = "alarm_body"
        const val EXTRA_AUDIO_PATH = "alarm_audio_path"
        const val EXTRA_NOTIFICATION_ID = "alarm_notification_id"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val powerManager = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
        val wakeLock = powerManager?.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "SharedDailies:AlarmWakeLock",
        )
        wakeLock?.acquire(10_000L)

        try {
            val dailyId = intent.getStringExtra(EXTRA_DAILY_ID) ?: return
            val title = intent.getStringExtra(EXTRA_TITLE) ?: "Shared Daily Alarm"
            val body = intent.getStringExtra(EXTRA_BODY) ?: "Tap to open alarm"
            val rawAudioPath = intent.getStringExtra(EXTRA_AUDIO_PATH)
            val safeAudioPath =
                AlarmSchedulerHelper.resolveSafeVoiceClipFile(context, rawAudioPath)?.path
            val notificationId =
                intent.getIntExtra(EXTRA_NOTIFICATION_ID, dailyId.hashCode())

            AlarmSchedulerHelper.removeRecord(context, notificationId)
            ensureChannel(context)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(EXTRA_DAILY_ID, dailyId)
                if (safeAudioPath != null) {
                    putExtra(EXTRA_AUDIO_PATH, safeAudioPath)
                }
            }
            val pendingFlags =
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            val fullScreenPending = PendingIntent.getActivity(
                context,
                notificationId,
                launchIntent,
                pendingFlags,
            )

            val builder = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_MAX)
                .setCategory(NotificationCompat.CATEGORY_ALARM)
                .setAutoCancel(true)
                .setFullScreenIntent(fullScreenPending, true)
                .setContentIntent(fullScreenPending)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                return
            }

            val manager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            runCatching {
                manager?.notify(notificationId, builder.build())
            }
        } finally {
            if (wakeLock?.isHeld == true) {
                wakeLock.release()
            }
        }
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return

        val alarmSound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
        val audioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        val channel = NotificationChannel(
            CHANNEL_ID,
            "Shared Dailies Alarms",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Scheduled Shared Dailies voice and ping alarms"
            enableVibration(true)
            if (alarmSound != null) {
                setSound(alarmSound, audioAttributes)
            }
        }
        manager.createNotificationChannel(channel)
    }
}
