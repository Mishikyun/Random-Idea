package com.shareddailies.shared_dailies

import android.Manifest
import android.app.AlarmManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val PERMISSIONS_CHANNEL = "com.shareddailies/permissions"
        private const val ALARMS_CHANNEL = "com.shareddailies/alarms"
        private const val AUDIO_CHANNEL = "com.shareddailies/audio"
        private const val REQUEST_NOTIFICATIONS_CODE = 1001
        private const val REQUEST_RECORD_AUDIO_CODE = 1002
    }

    private var pendingNotificationResult: MethodChannel.Result? = null
    private var pendingAudioPermissionResult: MethodChannel.Result? = null
    private var launchAlarmDailyId: String? = null

    private var mediaRecorder: MediaRecorder? = null
    private var currentRecordingFile: File? = null
    private var recordingStartMs: Long = 0L
    private var mediaPlayer: MediaPlayer? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        captureLaunchAlarm(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureLaunchAlarm(intent)
    }

    private fun captureLaunchAlarm(intent: Intent?) {
        val dailyId = intent?.getStringExtra(AlarmReceiver.EXTRA_DAILY_ID)
        if (!dailyId.isNullOrBlank()) {
            launchAlarmDailyId = dailyId
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PERMISSIONS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatus" -> result.success(readPermissionStatus())
                "requestNotifications" -> handleRequestNotifications(result)
                "requestExactAlarms" -> handleRequestExactAlarms(result)
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ALARMS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> handleScheduleAlarm(call.arguments, result)
                "cancelAlarm" -> handleCancelAlarm(call.arguments, result)
                "consumeLaunchAlarmDailyId" -> {
                    val dailyId = launchAlarmDailyId
                    launchAlarmDailyId = null
                    result.success(dailyId)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startRecording" -> handleStartRecording(result)
                "stopRecording" -> handleStopRecording(result)
                "cancelRecording" -> handleCancelRecording(call.arguments, result)
                "playFile" -> handlePlayFile(call.arguments, result)
                "stopPlayback" -> {
                    stopPlaybackInternal()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun readPermissionStatus(): Map<String, Boolean> {
        return mapOf(
            "notifications" to hasNotificationPermission(),
            "exactAlarms" to hasExactAlarmPermission(),
        )
    }

    private fun hasNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return true
        }
        return checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun hasExactAlarmPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return true
        }
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        return alarmManager?.canScheduleExactAlarms() ?: false
    }

    private fun handleRequestNotifications(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        if (hasNotificationPermission()) {
            result.success(true)
            return
        }
        pendingNotificationResult?.success(false)
        pendingNotificationResult = result
        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQUEST_NOTIFICATIONS_CODE,
        )
    }

    private fun handleRequestExactAlarms(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            result.success(true)
            return
        }
        if (hasExactAlarmPermission()) {
            result.success(true)
            return
        }
        val intent = Intent(
            Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
            Uri.parse("package:$packageName"),
        )
        startActivity(intent)
        result.success(hasExactAlarmPermission())
    }

    private fun handleScheduleAlarm(rawArgs: Any?, result: MethodChannel.Result) {
        val args = rawArgs as? Map<*, *>
        val id = (args?.get("id") as? Number)?.toInt()
        val triggerAtMs = (args?.get("triggerAtMs") as? Number)?.toLong()
        val dailyId = args?.get("dailyId") as? String
        val title = args?.get("title") as? String ?: "Shared Daily Alarm"
        val body = args?.get("body") as? String ?: "Scheduled Daily"
        val audioPath = args?.get("audioPath") as? String

        if (id == null || triggerAtMs == null || dailyId.isNullOrBlank()) {
            result.error("INVALID_ARGS", "Missing id, triggerAtMs, or dailyId", null)
            return
        }

        AlarmSchedulerHelper.scheduleAndPersist(
            context = this,
            id = id,
            triggerAtMs = triggerAtMs,
            dailyId = dailyId,
            title = title,
            body = body,
            audioPath = audioPath,
        )
        result.success(null)
    }

    private fun handleCancelAlarm(rawArgs: Any?, result: MethodChannel.Result) {
        val args = rawArgs as? Map<*, *>
        val id = (args?.get("id") as? Number)?.toInt() ?: run {
            result.success(null)
            return
        }
        AlarmSchedulerHelper.cancelAndRemove(this, id)
        result.success(null)
    }

    private fun handleStartRecording(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            pendingAudioPermissionResult?.success(false)
            pendingAudioPermissionResult = result
            requestPermissions(
                arrayOf(Manifest.permission.RECORD_AUDIO),
                REQUEST_RECORD_AUDIO_CODE,
            )
            return
        }
        result.success(startRecorderInternal())
    }

    private fun startRecorderInternal(): Boolean {
        return try {
            stopRecorderInternal()
            val dir = File(cacheDir, "voice_clips").apply { mkdirs() }
            val output = File(dir, "clip_${System.currentTimeMillis()}.m4a")
            val recorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(this)
            } else {
                @Suppress("DEPRECATION")
                MediaRecorder()
            }
            recorder.apply {
                setAudioSource(MediaRecorder.AudioSource.MIC)
                setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                setAudioEncodingBitRate(64_000)
                setAudioSamplingRate(24_000)
                setMaxDuration(15_000)
                setOutputFile(output.absolutePath)
                prepare()
                start()
            }
            mediaRecorder = recorder
            currentRecordingFile = output
            recordingStartMs = System.currentTimeMillis()
            true
        } catch (_: Exception) {
            stopRecorderInternal()
            false
        }
    }

    private fun handleStopRecording(result: MethodChannel.Result) {
        val file = currentRecordingFile
        val elapsedMs = (System.currentTimeMillis() - recordingStartMs).coerceAtLeast(0L)
        stopRecorderInternal()
        if (file != null && file.exists()) {
            result.success(
                mapOf(
                    "path" to file.absolutePath,
                    "durationMs" to elapsedMs.toInt(),
                ),
            )
        } else {
            result.success(null)
        }
    }

    private fun handleCancelRecording(rawArgs: Any?, result: MethodChannel.Result) {
        stopRecorderInternal()
        val args = rawArgs as? Map<*, *>
        val requestedPath = (args?.get("path") as? String) ?: currentRecordingFile?.path
        val safeTarget = AlarmSchedulerHelper.resolveSafeVoiceClipFile(this, requestedPath)
        if (safeTarget != null && safeTarget.exists()) {
            runCatching { safeTarget.delete() }
        }
        currentRecordingFile = null
        result.success(null)
    }

    private fun stopRecorderInternal() {
        mediaRecorder?.let { rec ->
            runCatching { rec.stop() }
            runCatching { rec.reset() }
            runCatching { rec.release() }
        }
        mediaRecorder = null
    }

    private fun handlePlayFile(rawArgs: Any?, result: MethodChannel.Result) {
        val args = rawArgs as? Map<*, *>
        val safeFile = AlarmSchedulerHelper.resolveSafeVoiceClipFile(
            this,
            args?.get("path") as? String,
        )
        if (safeFile == null || !safeFile.exists()) {
            result.success(null)
            return
        }
        stopPlaybackInternal()
        runCatching {
            mediaPlayer = MediaPlayer().apply {
                setDataSource(safeFile.path)
                setOnCompletionListener { stopPlaybackInternal() }
                prepare()
                start()
            }
        }
        result.success(null)
    }

    private fun stopPlaybackInternal() {
        mediaPlayer?.let { mp ->
            runCatching {
                if (mp.isPlaying) mp.stop()
            }
            runCatching { mp.release() }
        }
        mediaPlayer = null
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        when (requestCode) {
            REQUEST_NOTIFICATIONS_CODE -> {
                val granted = grantResults.isNotEmpty() &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED
                pendingNotificationResult?.success(granted)
                pendingNotificationResult = null
            }
            REQUEST_RECORD_AUDIO_CODE -> {
                val granted = grantResults.isNotEmpty() &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED
                val started = if (granted) startRecorderInternal() else false
                pendingAudioPermissionResult?.success(started)
                pendingAudioPermissionResult = null
            }
        }
    }

    override fun onDestroy() {
        stopRecorderInternal()
        stopPlaybackInternal()
        super.onDestroy()
    }
}
