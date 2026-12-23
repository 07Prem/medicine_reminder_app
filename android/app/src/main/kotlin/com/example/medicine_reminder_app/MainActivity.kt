package com.example.medicine_reminder_app

import android.accounts.AccountManager
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    companion object {
        private const val REQUEST_CHOOSE_GOOGLE_ACCOUNT = 9401
    }

    private var alarmPlayer: MediaPlayer? = null
    private var vibrator: Vibrator? = null
    private var pendingAccountResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "medicine_reminder/device"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getTimeZone" -> result.success(TimeZone.getDefault().id)
                "pickGoogleAccount" -> launchGoogleAccountPicker(result)
                "startAlarmRingtone" -> {
                    val sound = call.argument<String>("sound") ?: "Default"
                    startAlarmRingtone(sound)
                    result.success(true)
                }
                "stopAlarmRingtone" -> {
                    stopAlarmRingtone()
                    result.success(true)
                }
                "openExactAlarmSettings" -> {
                    openExactAlarmSettings()
                    result.success(true)
                }
                "openNotificationSettings" -> {
                    openNotificationSettings()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun launchGoogleAccountPicker(result: MethodChannel.Result) {
        // Cancel any previous unresolved request to avoid "Reply already submitted".
        pendingAccountResult?.success(null)
        pendingAccountResult = null

        try {
            val intent = AccountManager.newChooseAccountIntent(
                null,
                null,
                arrayOf("com.google"),
                null,
                null,
                null,
                null
            )
            pendingAccountResult = result
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_CHOOSE_GOOGLE_ACCOUNT)
        } catch (e: Exception) {
            pendingAccountResult = null
            result.error("ACCOUNT_PICKER_UNAVAILABLE", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_CHOOSE_GOOGLE_ACCOUNT) {
            val pending = pendingAccountResult
            pendingAccountResult = null
            if (pending != null) {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val accountName = data.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
                    pending.success(accountName)
                } else {
                    pending.success(null)
                }
            }
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun startAlarmRingtone(sound: String) {
        stopAlarmRingtone()
        if (sound == "Silent") return

        try {
            val uri = when (sound) {
                "Soft Chime" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                else -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            }

            if (uri != null) {
                val usage = if (sound == "Soft Chime") {
                    AudioAttributes.USAGE_NOTIFICATION
                } else {
                    AudioAttributes.USAGE_ALARM
                }
                val player = MediaPlayer()
                player.setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(usage)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                player.setDataSource(applicationContext, uri)
                player.isLooping = true
                player.prepare()
                player.start()
                alarmPlayer = player
            }
        } catch (_: Exception) {
            // Best-effort alarm sound playback
        }

        try {
            val vib = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                manager.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            vibrator = vib
            val pattern = if (sound == "Soft Chime") {
                longArrayOf(0, 300, 600, 300, 1200)
            } else {
                longArrayOf(0, 800, 400, 800, 400)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vib.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(pattern, 0)
            }
        } catch (_: Exception) {
            // Best-effort vibration
        }
    }

    private fun stopAlarmRingtone() {
        try {
            alarmPlayer?.let {
                if (it.isPlaying) {
                    it.stop()
                }
                it.release()
            }
        } catch (_: Exception) {
            // Ignore
        } finally {
            alarmPlayer = null
        }

        try {
            vibrator?.cancel()
        } catch (_: Exception) {
            // Ignore
        } finally {
            vibrator = null
        }
    }

    private fun openExactAlarmSettings() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                    data = Uri.parse("package:$packageName")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(intent)
            } else {
                openNotificationSettings()
            }
        } catch (_: Exception) {
            openNotificationSettings()
        }
    }

    private fun openNotificationSettings() {
        try {
            val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
        } catch (_: Exception) {
            val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(fallback)
        }
    }

    override fun onDestroy() {
        pendingAccountResult?.success(null)
        pendingAccountResult = null
        stopAlarmRingtone()
        super.onDestroy()
    }
}
