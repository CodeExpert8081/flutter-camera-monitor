package com.example.second_app

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Log
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.provider.Settings.System

class MainActivity : FlutterActivity() {
    private val CHANNEL = "system_settings_permission"
    private val ADMIN_CHANNEL = "screen_off_admin"
    private val OVERLAY_CHANNEL = "touch_overlay"
    private val SCHEDULE_CHANNEL = "schedule_service"
    private var touchCallbackChannel: MethodChannel? = null
    private var originalBrightness: Int = -1

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Set up touch callback channel
        touchCallbackChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, OVERLAY_CHANNEL)
        
        // Set up touch callback for overlay service
        TouchOverlayService.onTouchCallback = {
            touchCallbackChannel?.invokeMethod("onTouch", null)
        }

        // Device Admin Channel for screen on/off control
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ADMIN_CHANNEL)
            .setMethodCallHandler { call, result ->
                val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                val adminComponent = ComponentName(this, MyDeviceAdminReceiver::class.java)

                when (call.method) {
                    "isAdminActive" -> {
                        try {
                            result.success(dpm.isAdminActive(adminComponent))
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Error checking isAdminActive: ${e.message}", e)
                            result.success(false)
                        }
                    }
                    "requestAdmin" -> {
                        try {
                            // Opens the "Activate device admin app" screen
                            val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
                                putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, adminComponent)
                                putExtra(DevicePolicyManager.EXTRA_ADD_EXPLANATION, "Needed to turn off the screen according to schedule.")
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to open admin settings", e.toString())
                        }
                    }
                    "lockNow" -> {
                        try {
                            if (dpm.isAdminActive(adminComponent)) {
                                dpm.lockNow() // screen off immediately
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to lock screen", e.toString())
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canWrite" -> {
                        try {
                            result.success(Settings.System.canWrite(this))
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Error checking canWrite: ${e.message}", e)
                            result.success(false)
                        }
                    }
                    "openWriteSettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS)
                            intent.data = Uri.parse("package:$packageName")
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to open settings", e.toString())
                        }
                    }
                    "wakeScreen" -> {
                        try {
                            // Keep screen on - this will wake screen if it's off
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            window.addFlags(WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
                            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to wake screen", e.toString())
                        }
                    }
                    "turnScreenOff" -> {
                        try {
                            // Remove keep screen on flag to allow screen to turn off
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            window.clearFlags(WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
                            // Note: Regular apps cannot force screen off, only remove keep-on flag
                            // Screen will turn off naturally after timeout
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to turn screen off", e.toString())
                        }
                    }
                    "keepScreenOn" -> {
                        try {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to keep screen on", e.toString())
                        }
                    }
                    "clearKeepScreenOn" -> {
                        try {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to clear keep screen on", e.toString())
                        }
                    }
                    "canDrawOverlays" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                                result.success(Settings.canDrawOverlays(this))
                            } else {
                                result.success(true)
                            }
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Error checking canDrawOverlays: ${e.message}", e)
                            result.success(false)
                        }
                    }
                    "openOverlaySettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                                val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
                                intent.data = Uri.parse("package:$packageName")
                                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(intent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to open overlay settings", e.toString())
                        }
                    }
                    "startTouchOverlay" -> {
                        try {
                            val serviceIntent = Intent(this, TouchOverlayService::class.java)
                            serviceIntent.action = "START"
                            // Pass whether overlay should be black or transparent
                            val args = call.arguments as? Map<*, *>
                            val isBlackOverlay = args?.get("isBlackOverlay") as? Boolean ?: true
                            serviceIntent.putExtra("isBlackOverlay", isBlackOverlay)
                            
                            // Use regular service instead of foreground service
                            // Overlay service doesn't need to be foreground - it works fine as regular service
                            // This avoids Android 12+ restrictions on foreground services
                                startService(serviceIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to start overlay service", e.toString())
                        }
                    }
                    "stopTouchOverlay" -> {
                        try {
                            val serviceIntent = Intent(this, TouchOverlayService::class.java)
                            serviceIntent.action = "STOP"
                            stopService(serviceIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to stop overlay service", e.toString())
                        }
                    }
                    "setBrightness" -> {
                        try {
                            if (Settings.System.canWrite(this)) {
                                val brightnessValue = call.arguments as? Double ?: 0.0
                                // Save original brightness if not saved yet
                                if (originalBrightness == -1) {
                                    originalBrightness = Settings.System.getInt(
                                        contentResolver,
                                        Settings.System.SCREEN_BRIGHTNESS,
                                        -1
                                    )
                                }
                                // Convert 0.0-1.0 to 0-255
                                val brightnessInt = (brightnessValue * 255).toInt().coerceIn(0, 255)
                                
                                // Set brightness mode to manual (required for brightness changes to take effect)
                                try {
                                    Settings.System.putInt(
                                        contentResolver,
                                        Settings.System.SCREEN_BRIGHTNESS_MODE,
                                        Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL
                                    )
                                } catch (e: Exception) {
                                    Log.w("MainActivity", "Failed to set brightness mode to manual: ${e.message}")
                                }
                                
                                // Set the brightness value
                                Settings.System.putInt(
                                    contentResolver,
                                    Settings.System.SCREEN_BRIGHTNESS,
                                    brightnessInt
                                )
                                
                                Log.d("MainActivity", "Brightness set to: $brightnessInt (from $brightnessValue)")
                                result.success(true)
                            } else {
                                Log.e("MainActivity", "Cannot write system settings - permission not granted")
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Failed to set brightness: ${e.message}", e)
                            result.error("ERROR", "Failed to set brightness", e.toString())
                        }
                    }
                    "restoreBrightness" -> {
                        try {
                            if (Settings.System.canWrite(this)) {
                                // Set brightness to 75% (normal brightness) instead of restoring original
                                val normalBrightness = (0.75 * 255).toInt().coerceIn(0, 255)
                                
                                // Set brightness mode to manual (required for brightness changes to take effect)
                                try {
                                    Settings.System.putInt(
                                        contentResolver,
                                        Settings.System.SCREEN_BRIGHTNESS_MODE,
                                        Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL
                                    )
                                } catch (e: Exception) {
                                    Log.w("MainActivity", "Failed to set brightness mode to manual: ${e.message}")
                                }
                                
                                // Set the brightness value
                                Settings.System.putInt(
                                    contentResolver,
                                    Settings.System.SCREEN_BRIGHTNESS,
                                    normalBrightness
                                )
                                
                                Log.d("MainActivity", "Brightness restored to: $normalBrightness (75%)")
                                result.success(true)
                            } else {
                                Log.e("MainActivity", "Cannot write system settings - permission not granted")
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Failed to restore brightness: ${e.message}", e)
                            result.error("ERROR", "Failed to restore brightness", e.toString())
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        // Schedule Service Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCHEDULE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startScheduleService" -> {
                        try {
                            val serviceIntent = Intent(this, ScheduleCheckService::class.java)
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(serviceIntent)
                            } else {
                                startService(serviceIntent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Failed to start schedule service: ${e.message}", e)
                            result.error("ERROR", "Failed to start schedule service", e.toString())
                        }
                    }
                    "stopScheduleService" -> {
                        try {
                            val serviceIntent = Intent(this, ScheduleCheckService::class.java)
                            stopService(serviceIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            Log.e("MainActivity", "Failed to stop schedule service: ${e.message}", e)
                            result.error("ERROR", "Failed to stop schedule service", e.toString())
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        // Set up schedule check callback
        ScheduleCheckService.onScheduleCheckCallback = { isInSchedule ->
            // Send result to Flutter
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCHEDULE_CHANNEL)
                .invokeMethod("onScheduleCheck", mapOf("isInSchedule" to isInSchedule))
        }
    }
}
