package com.example.second_app

import android.app.*
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import android.view.WindowManager
import java.util.*

class ScheduleCheckService : Service() {
    private val CHANNEL_ID = "schedule_check_service"
    private val NOTIFICATION_ID = 3
    private var handler: Handler? = null
    private var scheduleCheckRunnable: Runnable? = null
    private val prefs: SharedPreferences by lazy {
        // Flutter SharedPreferences uses FlutterSharedPreferences
        applicationContext.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
    }

    companion object {
        private const val TAG = "ScheduleCheckService"
        var onScheduleCheckCallback: ((Boolean) -> Unit)? = null // true = in schedule, false = out of schedule
    }

    override fun onCreate() {
        super.onCreate()
        handler = Handler(Looper.getMainLooper())
        createNotificationChannel()
        Log.d(TAG, "ScheduleCheckService created")
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Schedule Check Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Monitors schedule and controls screen"
                setShowBadge(false)
            }
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val notificationBuilder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val iconRes = try {
            resources.getIdentifier("ic_launcher", "mipmap", packageName)
        } catch (e: Exception) {
            android.R.drawable.ic_menu_info_details
        }

        return notificationBuilder
            .setContentTitle("Camera Monitor")
            .setContentText("Monitoring schedule")
            .setSmallIcon(if (iconRes != 0) iconRes else android.R.drawable.ic_menu_info_details)
            .setOngoing(true)
            .setPriority(Notification.PRIORITY_LOW)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setShowWhen(false)
            .build()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "ScheduleCheckService started")
        startForeground(NOTIFICATION_ID, createNotification())
        startScheduleChecking()
        return START_STICKY
    }

    private fun startScheduleChecking() {
        stopScheduleChecking() // Stop any existing checks
        
        scheduleCheckRunnable = object : Runnable {
            override fun run() {
                try {
                    checkSchedule()
                } catch (e: Exception) {
                    Log.e(TAG, "Error in schedule check: ${e.message}", e)
                }
                // Schedule next check in 1 second
                handler?.postDelayed(this, 1000)
            }
        }
        
        handler?.post(scheduleCheckRunnable!!)
        Log.d(TAG, "Schedule checking started")
    }

    private fun stopScheduleChecking() {
        scheduleCheckRunnable?.let {
            handler?.removeCallbacks(it)
        }
        scheduleCheckRunnable = null
        Log.d(TAG, "Schedule checking stopped")
    }

    private fun checkSchedule() {
        try {
            val currentDay = getCurrentDay()
            val schedule = getSchedule(currentDay)
            
            val now = Calendar.getInstance()
            val currentHour = now.get(Calendar.HOUR_OF_DAY)
            val currentMinute = now.get(Calendar.MINUTE)
            
            val isInSchedule = if (!schedule.enabled) {
                false
            } else {
                val startHour = schedule.startTime / 100
                val startMinute = schedule.startTime % 100
                val endHour = schedule.endTime / 100
                val endMinute = schedule.endTime % 100
                
                val currentMinutes = currentHour * 60 + currentMinute
                val startMinutes = startHour * 60 + startMinute
                val endMinutes = endHour * 60 + endMinute
                
                if (startMinutes <= endMinutes) {
                    currentMinutes >= startMinutes && currentMinutes < endMinutes
                } else {
                    currentMinutes >= startMinutes || currentMinutes < endMinutes
                }
            }
            
            // Control screen directly (works even when Flutter is paused)
            if (isInSchedule) {
                // In schedule - keep screen on
                // This is handled by Flutter when active, but we notify anyway
                onScheduleCheckCallback?.invoke(true)
            } else {
                // Out of schedule - turn screen off using device admin
                val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                val adminComponent = ComponentName(this, MyDeviceAdminReceiver::class.java)
                if (dpm.isAdminActive(adminComponent)) {
                    try {
                        dpm.lockNow()
                        Log.d(TAG, "Screen turned off (out of schedule)")
                    } catch (e: Exception) {
                        Log.e(TAG, "Failed to lock screen: ${e.message}", e)
                    }
                }
                onScheduleCheckCallback?.invoke(false)
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error checking schedule: ${e.message}", e)
        }
    }

    private fun getCurrentDay(): String {
        val days = arrayOf("monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday")
        val calendar = Calendar.getInstance()
        var dayOfWeek = calendar.get(Calendar.DAY_OF_WEEK)
        // Convert Calendar day (1=Sunday) to our format (0=Monday)
        dayOfWeek = (dayOfWeek + 5) % 7
        return days[dayOfWeek]
    }

    private fun getSchedule(day: String): Schedule {
        val prefix = "schedule_$day"
        val enabled = prefs.getBoolean("${prefix}_enabled", true)
        val startHour = prefs.getInt("${prefix}_startHour", 8)
        val startMinute = prefs.getInt("${prefix}_startMinute", 0)
        val endHour = prefs.getInt("${prefix}_endHour", 22)
        val endMinute = prefs.getInt("${prefix}_endMinute", 0)
        
        val startTime = startHour * 100 + startMinute
        val endTime = endHour * 100 + endMinute
        
        return Schedule(enabled, startTime, endTime)
    }

    data class Schedule(val enabled: Boolean, val startTime: Int, val endTime: Int)

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        stopScheduleChecking()
        Log.d(TAG, "ScheduleCheckService destroyed")
    }
}
