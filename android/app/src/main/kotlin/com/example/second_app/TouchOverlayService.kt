package com.example.second_app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.graphics.PixelFormat
import android.graphics.Point
import android.os.Build
import android.os.IBinder
import android.view.Display
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.util.Log

class TouchOverlayService : Service() {
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private val CHANNEL_ID = "camera_monitor_service" // Same channel as Flutter app uses
    private val NOTIFICATION_ID = 2 // Different from main notification (which uses ID 1)
    
    companion object {
        var onTouchCallback: (() -> Unit)? = null
    }

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Camera Monitor Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Camera Monitor overlay service"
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

        // Try to use app icon, fallback to system icon
        val iconRes = try {
            resources.getIdentifier("ic_launcher", "mipmap", packageName)
        } catch (e: Exception) {
            android.R.drawable.ic_menu_info_details
        }
        
        return notificationBuilder
            .setContentTitle("Camera Monitor")
            .setContentText("Overlay service running")
            .setSmallIcon(if (iconRes != 0) iconRes else android.R.drawable.ic_menu_info_details)
            .setOngoing(true)
            .setPriority(Notification.PRIORITY_LOW)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setShowWhen(false)
            .build()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Ensure callback is set (it's set from MainActivity, but verify it's still there)
        if (onTouchCallback == null) {
            Log.w("TouchOverlayService", "Warning: onTouchCallback is null when starting overlay")
        }
        
        if (intent?.action == "START") {
            val isBlackOverlay = intent.getBooleanExtra("isBlackOverlay", true)
            // Start as foreground service to ensure it runs in background
            startForeground(NOTIFICATION_ID, createNotification())
            showOverlay(isBlackOverlay)
        } else if (intent?.action == "STOP") {
            hideOverlay()
            stopForeground(true)
            stopSelf()
        }
        return START_STICKY
    }

    private fun showOverlay(isBlackOverlay: Boolean) {
        // Remove existing overlay if any
        if (overlayView != null) {
            hideOverlay()
        }

        overlayView = View(this).apply {
            // Set background: black if isBlackOverlay is true, transparent otherwise
            if (isBlackOverlay) {
                setBackgroundColor(0xFF000000.toInt()) // Black color
            } else {
                setBackgroundColor(0x00000000.toInt()) // Transparent
            }
            // Make view extend into system bars for full screen coverage
            setFitsSystemWindows(false)
            // For Android 11+, use system window insets to extend into bars
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                setOnApplyWindowInsetsListener { _, insets ->
                    // View will extend into system bars
                    android.view.WindowInsets.CONSUMED
                }
            }
            setOnTouchListener { _, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        // Trigger callback on touch down
                        Log.d("TouchOverlayService", "Touch detected - ACTION_DOWN (black=$isBlackOverlay)")
                        onTouchCallback?.invoke()
                    }
                    MotionEvent.ACTION_MOVE -> {
                        // Trigger callback on movement (user is actively using device)
                        Log.d("TouchOverlayService", "Touch detected - ACTION_MOVE (black=$isBlackOverlay)")
                        onTouchCallback?.invoke()
                    }
                    MotionEvent.ACTION_UP -> {
                        // Also trigger on touch up to ensure we catch all interactions
                        Log.d("TouchOverlayService", "Touch detected - ACTION_UP (black=$isBlackOverlay)")
                        onTouchCallback?.invoke()
                    }
                }
                // Return true to consume touch for black overlay, false for transparent (let touches pass through)
                isBlackOverlay
            }
        }

        // Get actual screen dimensions
        val display: Display? = windowManager?.defaultDisplay
        val size = Point()
        display?.getRealSize(size) // getRealSize includes system bars in the size
        val screenWidth = size.x
        val screenHeight = size.y
        
        // Get status bar height to position overlay correctly
        var statusBarHeight = 0
        val resources = resources
        val resourceId = resources.getIdentifier("status_bar_height", "dimen", "android")
        if (resourceId > 0) {
            statusBarHeight = resources.getDimensionPixelSize(resourceId)
        }
        
        // Create layout params for full screen overlay including system bars
        // Use FLAG_LAYOUT_NO_LIMITS to allow negative coordinates and extend beyond screen bounds
        val params = WindowManager.LayoutParams(
            screenWidth,  // Full width
            screenHeight + statusBarHeight, // Height includes screen + status bar to cover everything
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
            WindowManager.LayoutParams.FLAG_LAYOUT_INSET_DECOR,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            // Use negative Y coordinate to extend into status bar area (covers battery icon)
            x = 0
            y = -statusBarHeight // Negative Y extends overlay above screen to cover status bar
            // Explicitly set dimensions
            width = screenWidth
            height = screenHeight + statusBarHeight
        }
        
        Log.d("TouchOverlayService", "Overlay: width=$screenWidth, height=${screenHeight + statusBarHeight}, y=-$statusBarHeight, statusBarHeight=$statusBarHeight")

        try {
            windowManager?.addView(overlayView, params)
            Log.d("TouchOverlayService", "Overlay shown")
        } catch (e: Exception) {
            Log.e("TouchOverlayService", "Error showing overlay: ${e.message}")
        }
    }

    private fun hideOverlay() {
        overlayView?.let {
            try {
                windowManager?.removeView(it)
                Log.d("TouchOverlayService", "Overlay hidden")
            } catch (e: Exception) {
                Log.e("TouchOverlayService", "Error hiding overlay: ${e.message}")
            }
        }
        overlayView = null
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        hideOverlay()
        // Don't clear the callback - it's set from MainActivity and should persist
        // Clearing it causes the callback to be null when service restarts
        // onTouchCallback = null
    }
}

