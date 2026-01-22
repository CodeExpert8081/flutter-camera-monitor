import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Touch Overlay Handler for system-wide touch detection
class TouchOverlayHandler {
  static const MethodChannel _channel = MethodChannel('system_settings_permission');
  static const MethodChannel _touchChannel = MethodChannel('touch_overlay');
  static Function()? _onTouchCallback;

  /// Check if app can draw overlays
  static Future<bool> canDrawOverlays() async {
    try {
      final result = await _channel.invokeMethod<bool>('canDrawOverlays');
      return result ?? false;
    } catch (e) {
      debugPrint('Error checking overlay permission: $e');
      return false;
    }
  }

  /// Open Android Settings page for overlay permission
  static Future<bool> openOverlaySettings() async {
    try {
      final result = await _channel.invokeMethod<bool>('openOverlaySettings');
      return result ?? false;
    } catch (e) {
      debugPrint('Error opening overlay settings: $e');
      return false;
    }
  }

  /// Start the touch overlay service
  /// [isBlackOverlay] - true for black overlay (hides screen), false for transparent (touch detection only)
  static Future<bool> startOverlay({bool isBlackOverlay = true}) async {
    try {
      final result = await _channel.invokeMethod<bool>('startTouchOverlay', {'isBlackOverlay': isBlackOverlay});
      return result ?? false;
    } catch (e) {
      debugPrint('Error starting touch overlay: $e');
      return false;
    }
  }

  /// Stop the touch overlay service
  static Future<bool> stopOverlay() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopTouchOverlay');
      return result ?? false;
    } catch (e) {
      debugPrint('Error stopping touch overlay: $e');
      return false;
    }
  }

  /// Set callback for touch events
  static void setOnTouchCallback(Function() callback) {
    _onTouchCallback = callback;
    _touchChannel.setMethodCallHandler((call) async {
      if (call.method == "onTouch") {
        _onTouchCallback?.call();
      }
    });
  }
}

// Schedule Service Handler for background schedule checking
class ScheduleServiceHandler {
  static const MethodChannel _channel = MethodChannel('schedule_service');
  static Function(bool)? _onScheduleCheckCallback;

  /// Start the background schedule check service
  static Future<bool> start() async {
    try {
      final result = await _channel.invokeMethod<bool>('startScheduleService');
      return result ?? false;
    } catch (e) {
      debugPrint('Error starting ScheduleService: $e');
      return false;
    }
  }

  /// Stop the background schedule check service
  static Future<bool> stop() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopScheduleService');
      return result ?? false;
    } catch (e) {
      debugPrint('Error stopping ScheduleService: $e');
      return false;
    }
  }

  /// Set callback for schedule check results
  static void setOnScheduleCheckCallback(Function(bool) callback) {
    _onScheduleCheckCallback = callback;
    _channel.setMethodCallHandler((call) async {
      if (call.method == "onScheduleCheck") {
        final args = call.arguments as Map<dynamic, dynamic>;
        final isInSchedule = args['isInSchedule'] as bool? ?? false;
        _onScheduleCheckCallback?.call(isInSchedule);
      }
    });
  }
}

// Screen Off Admin Handler for device admin screen control
class ScreenOffAdmin {
  static const MethodChannel _channel = MethodChannel('screen_off_admin');

  /// Check if device admin is active
  static Future<bool> isAdminActive() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAdminActive');
      return result ?? false;
    } catch (e) {
      debugPrint('Error checking admin status: $e');
      return false;
    }
  }

  /// Request device admin activation (opens Android settings)
  static Future<void> requestAdmin() async {
    try {
      await _channel.invokeMethod('requestAdmin');
    } catch (e) {
      debugPrint('Error requesting admin: $e');
    }
  }

  /// Lock screen (turn off) - requires active device admin
  static Future<bool> lockNow() async {
    try {
      final result = await _channel.invokeMethod<bool>('lockNow');
      return result ?? false;
    } catch (e) {
      debugPrint('Error locking screen: $e');
      return false;
    }
  }
}

// System Settings Permission Handler
class WriteSettingsPermission {
  static const MethodChannel _channel = MethodChannel('system_settings_permission');

  /// Check if app can write system settings
  static Future<bool> canWrite() async {
    try {
      final result = await _channel.invokeMethod<bool>('canWrite');
      return result ?? false;
    } catch (e) {
      debugPrint('Error checking write settings permission: $e');
      return false;
    }
  }

  /// Open Android Settings page where user toggles "Allow modify system settings"
  static Future<bool> openSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>('openWriteSettings');
      return result ?? false;
    } catch (e) {
      debugPrint('Error opening write settings: $e');
      return false;
    }
  }

  /// Wake screen on
  static Future<bool> wakeScreen() async {
    try {
      final result = await _channel.invokeMethod<bool>('wakeScreen');
      return result ?? false;
    } catch (e) {
      debugPrint('Error waking screen: $e');
      return false;
    }
  }

  /// Turn screen off
  static Future<bool> turnScreenOff() async {
    try {
      final result = await _channel.invokeMethod<bool>('turnScreenOff');
      return result ?? false;
    } catch (e) {
      debugPrint('Error turning screen off: $e');
      return false;
    }
  }

  /// Keep screen on
  static Future<bool> keepScreenOn() async {
    try {
      final result = await _channel.invokeMethod<bool>('keepScreenOn');
      return result ?? false;
    } catch (e) {
      debugPrint('Error keeping screen on: $e');
      return false;
    }
  }

  /// Clear keep screen on flag
  static Future<bool> clearKeepScreenOn() async {
    try {
      final result = await _channel.invokeMethod<bool>('clearKeepScreenOn');
      return result ?? false;
    } catch (e) {
      debugPrint('Error clearing keep screen on: $e');
      return false;
    }
  }

  /// Set system brightness (0.0 to 1.0)
  static Future<bool> setBrightness(double brightness) async {
    try {
      // Check if we have permission first
      final hasPermission = await WriteSettingsPermission.canWrite();
      if (!hasPermission) {
        debugPrint('WRITE_SETTINGS permission not granted - cannot set brightness');
        return false;
      }
      
      debugPrint('Setting brightness to: $brightness (${(brightness * 100).toStringAsFixed(0)}%)');
      final result = await _channel.invokeMethod<bool>('setBrightness', brightness);
      if (result == true) {
        debugPrint('Brightness set successfully');
      } else {
        debugPrint('Failed to set brightness - method returned false');
      }
      return result ?? false;
    } catch (e) {
      debugPrint('Error setting brightness: $e');
      return false;
    }
  }

  /// Set system brightness to normal (75%)
  static Future<bool> restoreBrightness() async {
    try {
      // Check if we have permission first
      final hasPermission = await WriteSettingsPermission.canWrite();
      if (!hasPermission) {
        debugPrint('WRITE_SETTINGS permission not granted - cannot restore brightness');
        return false;
      }
      
      debugPrint('Restoring brightness to 75% (normal)');
      final result = await _channel.invokeMethod<bool>('restoreBrightness');
      if (result == true) {
        debugPrint('Brightness restored successfully');
      } else {
        debugPrint('Failed to restore brightness - method returned false');
      }
      return result ?? false;
    } catch (e) {
      debugPrint('Error restoring brightness: $e');
      return false;
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Enable edge-to-edge display (full screen including status bar)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Camera Monitor',
      theme: ThemeData(useMaterial3: true),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return GlobalBrightnessController(
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}

// Global brightness controller that wraps all pages
class GlobalBrightnessController extends StatefulWidget {
  final Widget child;

  const GlobalBrightnessController({super.key, required this.child});

  @override
  State<GlobalBrightnessController> createState() => _GlobalBrightnessControllerState();
}

// Notification Service for foreground service
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static const String channelId = 'camera_monitor_service';
  static const String channelName = 'Camera Monitor Service';
  static const int notificationId = 1;

  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(initSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      importance: Importance.max, // Maximum importance to ensure visibility
      showBadge: true, // Show badge
      enableVibration: false,
      playSound: false,
      enableLights: true, // Enable LED light
    );
    await _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
  }

  static Future<void> showNotification({required bool isActive, required String statusText}) async {
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Camera Monitor brightness control service',
      importance: Importance.max, // Maximum importance for visibility
      priority: Priority.max, // Maximum priority to show in notification bar
      ongoing: true, // Persistent notification - cannot be dismissed
      autoCancel: false, // Don't auto-cancel
      showWhen: false,
      color: isActive ? const Color(0xFF4CAF50) : const Color(0xFF9E9E9E),
      colorized: true,
      icon: '@mipmap/ic_launcher',
      category: AndroidNotificationCategory.service,
      visibility: NotificationVisibility.public, // Show on lock screen
      fullScreenIntent: false,
      styleInformation: BigTextStyleInformation(
        statusText,
        contentTitle: isActive ? '🟢 Camera Monitor - Active' : '⚫ Camera Monitor - Inactive',
        summaryText: 'Running in background',
      ),
      ticker: isActive ? 'Camera Monitor is active' : 'Camera Monitor is inactive',
    );
    final NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      notificationId,
      isActive ? '🟢 Camera Monitor - Active' : '⚫ Camera Monitor - Inactive',
      statusText,
      details,
    );
  }

  static Future<void> updateNotificationStatus({required bool isActive, required String statusText}) async {
    await showNotification(isActive: isActive, statusText: statusText);
  }

  static Future<void> cancelNotification() async {
    await _notifications.cancel(notificationId);
  }
}

class _GlobalBrightnessControllerState extends State<GlobalBrightnessController>
    with WidgetsBindingObserver {
  Timer? _scheduleCheckTimer;
  Timer? _wakeTimer;
  Timer? _timerWatchdog; // Watchdog to ensure schedule timer keeps running
  
  // Static reference to allow resetting timer from anywhere in the app
  static _GlobalBrightnessControllerState? _instance;
  
  // Static method to reset inactivity timer from anywhere in the app
  static void resetInactivityTimer() {
    _instance?._resetInactivityTimer();
  }
  
  bool _isManuallyWoken = false;
  bool _shouldShowBlackOverlay = false;
  bool _isScreenControlActive = false;
  bool _isScheduleActive = false;
  bool _isScreenOn = true; // Track screen state
  bool _isBrightnessZero = false; // Track if brightness is set to 0%
  bool _isOverlayRunning = false; // Track if overlay service is currently running
  bool _isCheckingSchedule = false; // Prevent concurrent schedule checks
  bool _isAdminActive = false; // Track device admin status
  DateTime? _screenControlStartTime; // Track when screen control started
  DateTime? _lastScheduleCheckTime; // Track last successful schedule check
  bool _hasShownAdminDialog = false; // Prevent duplicate admin permission dialogs
  bool _hasShownOverlayDialog = false; // Prevent duplicate overlay permission dialogs
  bool _hasShownWriteSettingsDialog = false; // Prevent duplicate write settings permission dialogs

  @override
  void initState() {
    super.initState();
    _instance = this; // Set static reference
    WidgetsBinding.instance.addObserver(this);
    _initializeNotificationService();
    // Delay screen control until well after splash screen navigation completes
    // Splash is 3s + 0.5s transition = 3.5s, so wait 5s to be safe
    Future.delayed(const Duration(milliseconds: 5000), () {
      if (mounted) {
        _initScreenControl();
      }
    });
  }

  Future<void> _initializeNotificationService() async {
    await NotificationService.initialize();
    
    // Initialize schedules as disabled on first run
    final isFirstRun = await ScheduleService.isFirstRun();
    if (isFirstRun) {
      await ScheduleService.initializeSchedulesForFirstRun();
      debugPrint('First run detected - all schedules initialized as disabled');
    }
    
    // Request notification permission immediately to ensure notification can be shown
    try {
      final status = await Permission.notification.status;
      if (status.isDenied) {
        await Permission.notification.request();
      }
      // Show initial notification immediately after permission check
      if (status.isGranted || await Permission.notification.isGranted) {
        await NotificationService.showNotification(
          isActive: false,
          statusText: 'Initializing...',
        );
      }
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
      // Show notification anyway - it might still work
      await NotificationService.showNotification(
        isActive: false,
        statusText: 'Initializing...',
      );
    }
    
    // Check permissions with delay to avoid conflicts with app initialization
    // Only check permissions, don't show dialogs automatically on startup
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _checkAdminStatus(silent: true);
        _checkOverlayPermission(silent: true);
        _checkWriteSettingsPermission(silent: true);
      }
    });
    // Set up touch overlay callback for system-wide touch detection
    TouchOverlayHandler.setOnTouchCallback(() {
      // Reset 15-second inactivity timer on any touch (system, app, or other app)
      // Also wake screen if black overlay is showing
      debugPrint('Touch callback triggered - _shouldShowBlackOverlay: $_shouldShowBlackOverlay, _isScheduleActive: $_isScheduleActive, _isManuallyWoken: $_isManuallyWoken, _isOverlayRunning: $_isOverlayRunning');
      
      // Primary check: if overlay is running, we're out of schedule - wake screen immediately
      if (_isOverlayRunning) {
        debugPrint('Overlay is running (out of schedule) - calling _wakeScreen() immediately');
        // Wake screen immediately without waiting for state checks
        _wakeScreen(); // Fire and forget - async operation
        // Also reset timer immediately to ensure 15-second countdown starts
        _resetInactivityTimer();
        return;
      }
      
      // Secondary check: if manually woken, reset the 15-second timer
      if (_isManuallyWoken) {
        _resetInactivityTimer();
        debugPrint('Touch callback - resetting 15-second inactivity timer (manually woken)');
        return;
      }
      
      // If in schedule (overlay not running and schedule active), don't reset timer
      if (!_isOverlayRunning && _isScheduleActive) {
        debugPrint('Touch callback - in schedule, not resetting timer');
        return;
      }
      
      // Otherwise, reset timer (shouldn't normally reach here)
      _resetInactivityTimer();
      debugPrint('Touch callback - resetting inactivity timer');
    });
  }


  Future<void> _checkAdminStatus({bool silent = false}) async {
    try {
      final isActive = await ScreenOffAdmin.isAdminActive();
      if (mounted) {
        setState(() {
          _isAdminActive = isActive;
        });
      }
      if (!isActive && !silent && !_hasShownAdminDialog) {
        // Show dialog to request admin permission only if not silent and not already shown
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && !_hasShownAdminDialog) {
            _hasShownAdminDialog = true;
            _showAdminPermissionDialog();
          }
        });
      }
    } catch (e) {
      debugPrint('Error checking admin status: $e');
      // Don't show error to user, just log it
    }
  }

  void _showAdminPermissionDialog() {
    final navigatorContext = MyApp.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    
    try {
      showDialog(
        context: navigatorContext,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Device Admin Permission Required',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'To control the screen, you need to activate device admin:\n\n'
              '1. Click "OK"\n'
              '2. Tap "Activate" on the device admin screen\n'
              '3. Press "Back" to return to the app.',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  try {
                    Navigator.of(dialogContext).pop();
                    await ScreenOffAdmin.requestAdmin();
                  } catch (e) {
                    debugPrint('Error requesting admin permission: $e');
                    // Reset flag so dialog can be shown again if needed
                    _hasShownAdminDialog = false;
                  }
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      debugPrint('Error showing admin permission dialog: $e');
      _hasShownAdminDialog = false; // Reset flag on error
    }
  }

  Future<void> _checkOverlayPermission({bool silent = false}) async {
    try {
      final hasPermission = await TouchOverlayHandler.canDrawOverlays();
      if (!hasPermission && !silent && !_hasShownOverlayDialog) {
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted && !_hasShownOverlayDialog) {
            _hasShownOverlayDialog = true;
            _showOverlayPermissionDialog();
          }
        });
      }
    } catch (e) {
      debugPrint('Error checking overlay permission: $e');
      // Don't show error to user, just log it
    }
  }

  Future<void> _checkWriteSettingsPermission({bool silent = false}) async {
    try {
      final canWrite = await WriteSettingsPermission.canWrite();
      if (!canWrite && !silent && !_hasShownWriteSettingsDialog) {
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted && !_hasShownWriteSettingsDialog) {
            _hasShownWriteSettingsDialog = true;
            _showWriteSettingsPermissionDialog();
          }
        });
      }
    } catch (e) {
      debugPrint('Error checking write settings permission: $e');
      // Don't show error to user, just log it
    }
  }

  void _showWriteSettingsPermissionDialog() {
    final navigatorContext = MyApp.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    
    try {
      showDialog(
        context: navigatorContext,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'System Settings Permission Required',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'To control screen brightness, you need to enable "Modify system settings" permission:\n\n'
              '1. Click "OK"\n'
              '2. Toggle "Allow modify system settings" ON\n'
              '3. Press "Back" to return to the app.',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  try {
                    Navigator.of(dialogContext).pop();
                    await WriteSettingsPermission.openSettings();
                  } catch (e) {
                    debugPrint('Error opening write settings: $e');
                    // Reset flag so dialog can be shown again if needed
                    _hasShownWriteSettingsDialog = false;
                  }
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      debugPrint('Error showing write settings permission dialog: $e');
      _hasShownWriteSettingsDialog = false; // Reset flag on error
    }
  }

  void _showOverlayPermissionDialog() {
    final navigatorContext = MyApp.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    
    try {
      showDialog(
        context: navigatorContext,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Overlay Permission Required',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'To detect touches system-wide, you need to enable "Display over other apps" permission:\n\n'
              '1. Click "OK"\n'
              '2. Toggle "Display over other apps" ON\n'
              '3. Press "Back" to return to the app.',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  try {
                    Navigator.of(dialogContext).pop();
                    await TouchOverlayHandler.openOverlaySettings();
                  } catch (e) {
                    debugPrint('Error opening overlay settings: $e');
                    // Reset flag so dialog can be shown again if needed
                    _hasShownOverlayDialog = false;
                  }
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      debugPrint('Error showing overlay permission dialog: $e');
      _hasShownOverlayDialog = false; // Reset flag on error
    }
  }



  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // App is in foreground - ensure all functions work properly
      debugPrint('App resumed - ensuring foreground functionality');
      
      // Screen turned on - check if we need to handle wake
      if (!_isScreenOn) {
        _isScreenOn = true;
        _handleScreenWake();
      }
      
      // Re-check admin status when app resumes
      // Re-check permissions silently when app resumes (don't show dialogs automatically)
      // Reset dialog flags when app resumes so dialogs can be shown again if permissions are still missing
      _hasShownAdminDialog = false;
      _hasShownOverlayDialog = false;
      _hasShownWriteSettingsDialog = false;
      
      _checkAdminStatus(silent: true);
      _checkOverlayPermission(silent: true);
      _checkWriteSettingsPermission(silent: true);
      
      // Always ensure schedule check timer is running if screen control is active
      _ensureScheduleTimerRunning();
      
      // Immediately check schedule and update brightness when app resumes
      _checkScheduleAndUpdateBrightness();
      
      // Re-register touch callback to ensure it's active
      TouchOverlayHandler.setOnTouchCallback(() {
        debugPrint('Touch callback triggered (foreground) - _shouldShowBlackOverlay: $_shouldShowBlackOverlay, _isScheduleActive: $_isScheduleActive, _isManuallyWoken: $_isManuallyWoken');
        if (_shouldShowBlackOverlay && !_isScheduleActive) {
          debugPrint('Calling _wakeScreen() from touch callback (foreground)');
          _wakeScreen();
        } else {
          // Reset timer on any touch when in foreground
          _resetInactivityTimer();
        }
      });
    } else if (state == AppLifecycleState.paused) {
      // App is in background - ensure timer continues running and notification is visible
      debugPrint('App paused - ensuring background operation continues');
      _isScreenOn = false;
      // Ensure timer keeps running in background
      _ensureScheduleTimerRunning();
      // Ensure notification is visible in background
      _ensureNotificationVisible();
      // Re-register touch callback for background operation
      TouchOverlayHandler.setOnTouchCallback(() {
        debugPrint('Touch callback triggered (background) - _shouldShowBlackOverlay: $_shouldShowBlackOverlay, _isScheduleActive: $_isScheduleActive, _isManuallyWoken: $_isManuallyWoken');
        if (_shouldShowBlackOverlay && !_isScheduleActive) {
          debugPrint('Calling _wakeScreen() from touch callback (background)');
          _wakeScreen();
        }
      });
    } else if (state == AppLifecycleState.inactive) {
      debugPrint('App inactive - ensuring timer continues');
      // Ensure timer keeps running
      _ensureScheduleTimerRunning();
      // Ensure notification is visible
      _ensureNotificationVisible();
    } else if (state == AppLifecycleState.detached) {
      debugPrint('App detached');
    } else if (state == AppLifecycleState.hidden) {
      debugPrint('App hidden - ensuring timer continues');
      // Ensure timer keeps running
      _ensureScheduleTimerRunning();
      // Ensure notification is visible
      _ensureNotificationVisible();
    }
  }
  
  // Ensure schedule timer is running - call this periodically to prevent timer from stopping
  // Works in both foreground and background
  void _ensureScheduleTimerRunning() {
    if (!_isScreenControlActive) {
      return;
    }
    
    // Don't check mounted - timer should run even in background
    // Check if timer is null or not active
    if (_scheduleCheckTimer == null || !_scheduleCheckTimer!.isActive) {
      debugPrint('Schedule timer is not running - restarting it (foreground/background)');
      _scheduleCheckTimer?.cancel();
      _startScheduleTimer();
    }
    
    // Check if last schedule check was too long ago (more than 5 seconds)
    // This indicates the timer might have stopped
    if (_lastScheduleCheckTime != null) {
      final timeSinceLastCheck = DateTime.now().difference(_lastScheduleCheckTime!).inSeconds;
      if (timeSinceLastCheck > 5) {
        debugPrint('WARNING: Last schedule check was ${timeSinceLastCheck}s ago - timer may have stopped');
        _scheduleCheckTimer?.cancel();
        _startScheduleTimer();
        // Force immediate check (works in background too)
        _checkScheduleAndUpdateBrightness();
      }
    }
  }
  
  // Start the schedule check timer with proper error handling
  // Timer continues running in background to ensure schedule checks work
  void _startScheduleTimer() {
    _scheduleCheckTimer?.cancel();
    _scheduleCheckTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        try {
          // Continue running even in background - only check if screen control is active
          // Don't check mounted - timer should work in background
          if (_isScreenControlActive) {
            _checkScheduleAndUpdateBrightness();
          }
          // Only cancel if screen control is explicitly disabled, not just because app is in background
        } catch (e) {
          debugPrint('ERROR in schedule timer callback: $e');
          debugPrint('Stack trace: ${StackTrace.current}');
          // Don't cancel timer on error - let it continue
          // The watchdog will restart it if needed
        }
      },
    );
    debugPrint('Schedule timer started (works in foreground and background)');
  }
  
  // Start watchdog timer to ensure schedule timer keeps running
  // Works in both foreground and background
  void _startTimerWatchdog() {
    _timerWatchdog?.cancel();
    _timerWatchdog = Timer.periodic(
      const Duration(seconds: 10), // Check every 10 seconds
      (timer) {
        // Continue monitoring even in background - only check if screen control is active
        // Don't check mounted - watchdog should work in background
        if (!_isScreenControlActive) {
          timer.cancel();
          return;
        }
        _ensureScheduleTimerRunning();
      },
    );
    debugPrint('Timer watchdog started (works in foreground and background)');
  }

  // Ensure notification is visible - especially important when app is in background
  void _ensureNotificationVisible() {
    if (!_isScreenControlActive) {
      return;
    }
    
    // Update notification to ensure it's visible in notification bar
    // This is especially important when app goes to background
    final isActive = _isScheduleActive;
    final statusText = _isScheduleActive 
        ? 'Active: Schedule running'
        : (_shouldShowBlackOverlay 
            ? 'Inactive: Outside schedule' 
            : 'Monitoring schedule');
    
    NotificationService.updateNotificationStatus(
      isActive: isActive,
      statusText: statusText,
    );
  }

  void _handleScreenWake() {
    // Only handle wake if we're in out-of-schedule state
    if (!_isScreenControlActive) return;
    if (!_shouldShowBlackOverlay || _isScheduleActive) return;
    
    // If already manually woken, just reset 20-second timer
    if (_isManuallyWoken) {
      _resetInactivityTimer();
      return;
    }

    // User touched screen while out of schedule - wake it for 20 seconds
    _wakeScreen();
  }

  Future<void> _initScreenControl() async {
    try {
      // Wait to ensure navigation from splash screen is definitely complete
      await Future.delayed(const Duration(milliseconds: 1000));
      
      // Only activate if still mounted (navigation completed)
      if (!mounted) return;
      
      // Activate screen control after splash screen navigation
      if (mounted) {
        setState(() {
          _isScreenControlActive = true;
          _screenControlStartTime = DateTime.now();
        });
      }
      
      // Check WRITE_SETTINGS permission for brightness control
      final canWriteSettings = await WriteSettingsPermission.canWrite();
      if (!canWriteSettings) {
        debugPrint('WRITE_SETTINGS permission not granted');
      } else {
        debugPrint('WRITE_SETTINGS permission granted');
      }
      
      // Start foreground service notification
      await NotificationService.showNotification(
        isActive: false,
        statusText: 'Initializing...',
      );
      
      // Wait a bit more before starting schedule checks to ensure UI is ready
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!mounted) return;
      
      // Start native schedule check service for background operation
      await ScheduleServiceHandler.start();
      
      // Set up callback to receive schedule check results from native service
      ScheduleServiceHandler.setOnScheduleCheckCallback((isInSchedule) {
        // Handle schedule check result from native service
        if (_isScreenControlActive && !_isManuallyWoken) {
          _handleNativeScheduleCheck(isInSchedule);
        }
      });
      
      // Also keep Flutter timer running as backup
      _startScheduleTimer();
      _startTimerWatchdog();
      
      // Initial check - delay to ensure navigation completed
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (mounted) {
          _checkScheduleAndUpdateBrightness();
        }
      });
    } catch (e) {
      debugPrint('Error initializing screen control: $e');
    }
  }

  String _getCurrentDay() {
    final now = DateTime.now();
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    return days[now.weekday - 1];
  }

  Future<void> _handleNativeScheduleCheck(bool isInSchedule) async {
    // This is called from native service when schedule check happens in background
    try {
      if (isInSchedule) {
        // In schedule - keep screen on
        await WriteSettingsPermission.keepScreenOn();
        if (mounted) {
          setState(() {
            _shouldShowBlackOverlay = false;
            _isScheduleActive = true;
            _isScreenOn = true;
          });
        }
      } else {
        // Out of schedule - turn screen off (only if not manually woken)
        if (!_isManuallyWoken && _isAdminActive) {
          await ScreenOffAdmin.lockNow();
          if (mounted) {
            setState(() {
              _shouldShowBlackOverlay = true;
              _isScheduleActive = false;
              _isScreenOn = false;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error handling native schedule check: $e');
    }
  }

  bool _isTimeInRange(TimeOfDay current, TimeOfDay start, TimeOfDay end) {
    final currentMinutes = current.hour * 60 + current.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    if (startMinutes <= endMinutes) {
      return currentMinutes >= startMinutes && currentMinutes < endMinutes;
    } else {
      return currentMinutes >= startMinutes || currentMinutes < endMinutes;
    }
  }

  Future<void> _checkScheduleAndUpdateBrightness() async {
    // Don't check if screen control is not active yet (splash screen still showing)
    if (!_isScreenControlActive) {
      return;
    }

    // Update last check time
    _lastScheduleCheckTime = DateTime.now();

    // Prevent concurrent schedule checks, but don't block if check is taking too long
    if (_isCheckingSchedule) {
      // If check is stuck, allow it after 2 seconds
      await Future.delayed(const Duration(milliseconds: 100));
      if (_isCheckingSchedule) {
        debugPrint('Schedule check already in progress, skipping duplicate check');
        return;
      }
    }
    _isCheckingSchedule = true;

    try {
      final currentDay = _getCurrentDay();
      final schedule = await ScheduleService.getSchedule(currentDay);
      
      // Check if we're in schedule first
      final now = TimeOfDay.now();
      final isInRange = schedule.enabled ? _isTimeInRange(now, schedule.startTime, schedule.endTime) : false;
      
      debugPrint('Schedule check: day=$currentDay, enabled=${schedule.enabled}, time=${_formatTime(now)}, range=${_formatTime(schedule.startTime)}-${_formatTime(schedule.endTime)}, inRange=$isInRange');
      
      // If screen is manually woken (user touched screen while off), check schedule first
      // If we're now in schedule, reset the manual wake flag
      if (_isManuallyWoken) {
        if (schedule.enabled && isInRange) {
          // Schedule is now active - reset manual wake flag
          debugPrint('Schedule is now active - resetting _isManuallyWoken flag');
          _isManuallyWoken = false;
          _wakeTimer?.cancel(); // Cancel any pending inactivity timer
          // Continue with normal schedule handling below
        } else {
          // Still out of schedule and manually woken - let 15-second timer handle it
          debugPrint('Still manually woken and out of schedule - timer will handle screen off');
          WriteSettingsPermission.keepScreenOn();
          // Only set brightness to 75% if it's currently at 0%
          if (_isBrightnessZero) {
            final brightnessSet = await WriteSettingsPermission.setBrightness(0.75);
            if (brightnessSet) {
              _isBrightnessZero = false;
            }
          }
          if (mounted) {
            setState(() {
              _shouldShowBlackOverlay = false;
              _isScreenOn = true;
            });
          }
          return; // Don't run schedule check - timer will handle screen off
        }
      }
      
      if (!schedule.enabled) {
        // Schedule disabled - keep screen on, set brightness to 75% (normal), hide overlay
        debugPrint('Schedule check: SCHEDULE DISABLED');
        
        // Reset manual wake flag when schedule is disabled
        if (_isManuallyWoken) {
          debugPrint('Schedule disabled - resetting _isManuallyWoken flag');
          _isManuallyWoken = false;
          _wakeTimer?.cancel(); // Cancel any pending inactivity timer
        }
        
        await WriteSettingsPermission.keepScreenOn();
        // Only set brightness to 75% if it's currently at 0%
        if (_isBrightnessZero) {
          final brightnessSet = await WriteSettingsPermission.setBrightness(0.75);
          if (brightnessSet) {
            _isBrightnessZero = false;
            debugPrint('Brightness set to 75% (schedule disabled)');
          }
        }
        // Stop system-wide overlay if running
        if (_isOverlayRunning) {
          debugPrint('Stopping overlay (schedule disabled)');
          await _stopSystemTouchOverlay();
        }
        if (mounted) {
          setState(() {
            _shouldShowBlackOverlay = false;
            _isScheduleActive = false;
          });
        }
        await NotificationService.updateNotificationStatus(
          isActive: false,
          statusText: 'Schedule disabled',
        );
      return;
    }

      if (isInRange) {
        // In schedule - keep screen on, set brightness to 75% (normal), hide overlay
        debugPrint('Schedule check: IN SCHEDULE (${_formatTime(schedule.startTime)} - ${_formatTime(schedule.endTime)})');
        
        // Reset manual wake flag when entering schedule
        if (_isManuallyWoken) {
          debugPrint('Entering schedule - resetting _isManuallyWoken flag');
          _isManuallyWoken = false;
          _wakeTimer?.cancel(); // Cancel any pending inactivity timer
        }
        
        await WriteSettingsPermission.keepScreenOn();
        // Only set brightness to 75% if it's currently at 0%
        if (_isBrightnessZero) {
          final brightnessSet = await WriteSettingsPermission.setBrightness(0.75);
          if (brightnessSet) {
            _isBrightnessZero = false;
            debugPrint('Brightness set to 75% (in schedule)');
          }
        }
        
        // Update state first
        if (mounted) {
          setState(() {
            _shouldShowBlackOverlay = false;
            _isScheduleActive = true;
            _isScreenOn = true;
          });
        }
        
        // Stop overlay only if it's running (don't restart if already stopped)
        if (_isOverlayRunning) {
          debugPrint('Stopping overlay (in schedule)');
          await _stopSystemTouchOverlay();
        } else {
          debugPrint('Overlay already stopped (in schedule) - keeping state');
        }
        
        await NotificationService.updateNotificationStatus(
          isActive: true,
          statusText: 'Active: ${_formatTime(schedule.startTime)} - ${_formatTime(schedule.endTime)}',
        );
    } else {
        // Out of schedule - show black overlay and set brightness to 0%
        debugPrint('Schedule check: OUT OF SCHEDULE (current: ${_formatTime(now)}, schedule: ${_formatTime(schedule.startTime)} - ${_formatTime(schedule.endTime)})');
        debugPrint('Out of schedule - _isManuallyWoken: $_isManuallyWoken, _isOverlayRunning: $_isOverlayRunning, _shouldShowBlackOverlay: $_shouldShowBlackOverlay, _isScheduleActive: $_isScheduleActive');
        
        // Check if enough time has passed since screen control started (only for initial startup)
        final timeSinceStart = _screenControlStartTime != null 
            ? DateTime.now().difference(_screenControlStartTime!).inSeconds 
            : 10; // Default to 10 if not set (shouldn't happen)
        
        // Always apply out-of-schedule state if enough time has passed (>= 3 seconds)
        if (timeSinceStart >= 3) {
          // Set brightness to 0% (only if not already set)
          if (!_isBrightnessZero) {
            final brightnessSet = await WriteSettingsPermission.setBrightness(0.0);
            if (brightnessSet) {
              _isBrightnessZero = true;
              debugPrint('Brightness set to 0% (out of schedule)');
            } else {
              debugPrint('WARNING: Failed to set brightness to 0%');
            }
          } else {
            debugPrint('Brightness already at 0% (out of schedule) - keeping state');
          }
          
          // Update state first
          if (mounted) {
            setState(() {
              _shouldShowBlackOverlay = true;
              _isScheduleActive = false;
              _isScreenOn = false;
            });
          }
          
          // Start overlay only if it's not running (don't restart if already running)
          if (!_isOverlayRunning) {
            debugPrint('Starting black overlay (out of schedule)');
            await _startSystemTouchOverlay(isBlackOverlay: true);
          } else {
            debugPrint('Overlay already running (out of schedule) - keeping state');
          }
          
          await NotificationService.updateNotificationStatus(
            isActive: false,
            statusText: 'Inactive: Outside schedule',
          );
          
          debugPrint('Out-of-schedule state checked and applied');
        } else {
          // Not enough time passed yet (initial startup) - just update notification, don't start overlay
          debugPrint('Waiting for initial startup delay (${timeSinceStart}s < 3s)');
          await NotificationService.updateNotificationStatus(
            isActive: false,
            statusText: 'Inactive: Outside schedule (waiting...)',
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('ERROR checking schedule: $e');
      debugPrint('Stack trace: $stackTrace');
      // Ensure flag is reset even on error
      _isCheckingSchedule = false;
      // Try to restart timer if it stopped due to error
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _isScreenControlActive) {
          _ensureScheduleTimerRunning();
        }
      });
    } finally {
      _isCheckingSchedule = false;
    }
  }

  Future<void> _wakeScreen() async {
    debugPrint('_wakeScreen() called - _isScreenControlActive: $_isScreenControlActive, _shouldShowBlackOverlay: $_shouldShowBlackOverlay, _isScheduleActive: $_isScheduleActive, _isManuallyWoken: $_isManuallyWoken');
    // Don't wake if screen control is not active yet
    if (!_isScreenControlActive) {
      debugPrint('_wakeScreen() aborted: screen control not active');
      return;
    }

    // If overlay is running, always wake (overlay running = out of schedule, regardless of state flags)
    if (!_isOverlayRunning) {
      // Only check state flags if overlay is not running
      if (!_shouldShowBlackOverlay || _isScheduleActive) {
        debugPrint('_wakeScreen() aborted: not in out-of-schedule state and overlay not running');
        // Still reset timer if user is interacting
        _resetInactivityTimer();
        return;
      }
    }

    // If screen is already woken, just reset the 15-second inactivity timer
    if (_isManuallyWoken) {
      debugPrint('_wakeScreen() - already woken, resetting timer');
      _resetInactivityTimer();
      return;
    }

    // First time waking - hide black overlay, restore brightness and keep it on for 15 seconds
    _isManuallyWoken = true;
    
    // ALWAYS stop the overlay first, regardless of flag state (to ensure it's stopped)
    debugPrint('Waking screen - stopping black overlay first');
    // Force stop by setting flag and calling stop directly
    _isOverlayRunning = false;
    try {
      await TouchOverlayHandler.stopOverlay();
      // Wait to ensure service fully stops
      await Future.delayed(const Duration(milliseconds: 300));
      debugPrint('Black overlay stopped successfully');
    } catch (e) {
      debugPrint('Error stopping overlay in wakeScreen: $e');
      // Continue anyway
      await Future.delayed(const Duration(milliseconds: 300));
    }
    
    // Set brightness to 75% (normal brightness) when overlay is clicked
    // Only set if it's currently at 0%
    if (_isBrightnessZero) {
      final brightnessSet = await WriteSettingsPermission.setBrightness(0.75);
      if (brightnessSet) {
        _isBrightnessZero = false;
      }
    }
    
      // Wake screen and set keep-screen-on flag
      await WriteSettingsPermission.wakeScreen();
      await WriteSettingsPermission.keepScreenOn();
    
      if (mounted) {
        setState(() {
          _shouldShowBlackOverlay = false;
          _isScreenOn = true;
          _isScheduleActive = false;
        });
      }
    
      // Don't start transparent overlay - just stop the overlay completely
      // The screen is now visible and user can interact normally
      // We'll restart the black overlay after 15 seconds of inactivity via the timer
      // No need for transparent overlay - it was blocking touches
      
      // Start 15-second inactivity timer (already reset by touch callback, but ensure it's set)
      _resetInactivityTimer();
      debugPrint('Screen woken successfully - 15-second inactivity timer started');
  }

  Future<void> _startSystemTouchOverlay({bool isBlackOverlay = true}) async {
    // Always stop overlay first if it's running (to switch modes or restart)
    // This ensures clean state before starting new overlay
    if (_isOverlayRunning) {
      debugPrint('Overlay already running, stopping first before restarting with new mode (black=$isBlackOverlay)');
      // Force stop - set flag to false first to allow stop to proceed
      _isOverlayRunning = false;
      try {
        await TouchOverlayHandler.stopOverlay();
        // Wait longer to ensure service fully stops
        await Future.delayed(const Duration(milliseconds: 300));
        debugPrint('Previous overlay stopped, ready to start new one');
      } catch (e) {
        debugPrint('Error stopping previous overlay: $e');
        // Continue anyway - try to start new overlay
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }

    final hasOverlayPermission = await TouchOverlayHandler.canDrawOverlays();
    if (hasOverlayPermission) {
      final success = await TouchOverlayHandler.startOverlay(isBlackOverlay: isBlackOverlay);
      if (success) {
        _isOverlayRunning = true;
        // Ensure state flags are in sync when overlay starts (out of schedule)
        if (mounted && isBlackOverlay) {
          setState(() {
            _shouldShowBlackOverlay = true;
            _isScheduleActive = false;
          });
        }
        debugPrint('System-wide touch overlay started (black=$isBlackOverlay) - will detect touches anywhere on device');
      } else {
        debugPrint('Failed to start system-wide touch overlay');
        _isOverlayRunning = false;
      }
    } else {
      debugPrint('Overlay permission not granted, cannot start system-wide touch detection');
      // Request permission again (silently, don't show dialog automatically)
      _checkOverlayPermission(silent: true);
    }
  }

  Future<void> _stopSystemTouchOverlay() async {
    // Always try to stop, even if flag says not running (in case of state inconsistency)
    if (!_isOverlayRunning) {
      debugPrint('Overlay flag says not running, but attempting stop anyway to ensure clean state');
      try {
        await TouchOverlayHandler.stopOverlay();
        await Future.delayed(const Duration(milliseconds: 150));
      } catch (e) {
        debugPrint('Error stopping overlay (flag was false): $e');
      }
      return;
    }

    try {
      // Mark as not running first to prevent race conditions
      _isOverlayRunning = false;
      await TouchOverlayHandler.stopOverlay();
      // Wait longer to ensure service actually stops completely
      await Future.delayed(const Duration(milliseconds: 250));
      // Ensure state flags are in sync when overlay stops (in schedule)
      if (mounted) {
        setState(() {
          _shouldShowBlackOverlay = false;
          _isScheduleActive = true;
        });
      }
      debugPrint('System-wide touch overlay stopped');
    } catch (e) {
      debugPrint('Error stopping overlay: $e');
      // Ensure flag is set even if there was an error
      _isOverlayRunning = false;
      if (mounted) {
        setState(() {
          _shouldShowBlackOverlay = false;
          _isScheduleActive = true;
        });
      }
    }
  }

  void _resetInactivityTimer() {
    // Only reset timer if:
    // 1. Screen is manually woken, OR
    // 2. Overlay is running (out of schedule - user can wake screen)
    // Don't reset timer if we're in schedule (overlay not running and schedule active)
    if (!_isManuallyWoken && !_isOverlayRunning) {
      // Not manually woken and overlay not running (in schedule) - don't reset timer
      debugPrint('Timer reset skipped - in schedule or not manually woken');
      return;
    }
    
    // Cancel existing timer
    _wakeTimer?.cancel();
    debugPrint('Resetting 15-second inactivity timer due to screen tap or interaction');
    
    // Start new 15-second inactivity timer
    _wakeTimer = Timer(const Duration(seconds: 15), () async {
      // 15 seconds of inactivity - show black overlay and set brightness to 0%
      if (!mounted) return;
      
      debugPrint('15 seconds of inactivity - turning screen off');
      _isManuallyWoken = false;
      
      // Clear keep screen on flag to allow screen to turn off
      await WriteSettingsPermission.clearKeepScreenOn();
      
      // Set brightness to 0%
      final brightnessSet = await WriteSettingsPermission.setBrightness(0.0);
      if (brightnessSet) {
        _isBrightnessZero = true;
      }
      
      // Update state first
      if (mounted) {
        setState(() {
          _shouldShowBlackOverlay = true;
          _isScheduleActive = false;
          _isScreenOn = false;
        });
      }
      
      // Start system-wide black overlay (black mode) only if not already running
      if (!_isOverlayRunning) {
        // Delay overlay start to ensure navigation completed
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          debugPrint('Timer expired - starting new black overlay');
          await _startSystemTouchOverlay(isBlackOverlay: true);
        }
      }
      
      // Re-register callback to ensure it's active (works on other apps too)
      if (mounted) {
        debugPrint('Re-registering touch callback after timer expiry');
        TouchOverlayHandler.setOnTouchCallback(() {
          debugPrint('Touch callback triggered (after timer) - _shouldShowBlackOverlay: $_shouldShowBlackOverlay, _isScheduleActive: $_isScheduleActive, _isManuallyWoken: $_isManuallyWoken, _isOverlayRunning: $_isOverlayRunning');
          
          // Primary check: if overlay is running, we're out of schedule - wake screen immediately
          if (_isOverlayRunning) {
            debugPrint('Overlay is running (out of schedule) - calling _wakeScreen() immediately');
            _wakeScreen(); // Fire and forget - async operation
            // Also reset timer immediately to ensure 15-second countdown starts
            _resetInactivityTimer();
            return;
          }
          
          // Secondary check: if manually woken, reset the 15-second timer
          if (_isManuallyWoken) {
            _resetInactivityTimer();
            debugPrint('Touch callback - resetting 15-second inactivity timer (manually woken)');
            return;
          }
          
          // If in schedule (overlay not running and schedule active), don't reset timer
          if (!_isOverlayRunning && _isScheduleActive) {
            debugPrint('Touch callback - in schedule, not resetting timer');
            return;
          }
          
          // Otherwise, reset timer
          _resetInactivityTimer();
          debugPrint('Touch callback - resetting inactivity timer');
        });
      }
      
    // Clear keep screen on flag
    await WriteSettingsPermission.clearKeepScreenOn();
      
      if (mounted) {
        setState(() {
          _shouldShowBlackOverlay = true;
          _isScreenOn = false;
        });
  }
    });
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void dispose() {
    _instance = null; // Clear static reference
    WidgetsBinding.instance.removeObserver(this);
    _scheduleCheckTimer?.cancel();
    _wakeTimer?.cancel();
    _timerWatchdog?.cancel();
    // Clean up overlay service (fire and forget since dispose can't be async)
    if (_isOverlayRunning) {
      _stopSystemTouchOverlay();
    }
    // Set brightness to 75% (normal) if it was set to 0%
    if (_isBrightnessZero) {
      WriteSettingsPermission.setBrightness(0.75);
    }
    // Clear keep screen on flag
    WriteSettingsPermission.clearKeepScreenOn();
    // Stop native schedule service
    ScheduleServiceHandler.stop();
    NotificationService.cancelNotification();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // System-wide black overlay is handled by TouchOverlayService
    // No need for in-app overlay widget
    return widget.child;
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
    _navigateToCamera();
  }

  _navigateToCamera() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    
    try {
      // Use navigatorKey for more reliable navigation
      final navigator = MyApp.navigatorKey.currentState;
      if (navigator != null && mounted) {
        navigator.pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const CameraPreviewPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
        // Mark navigation as completed
        debugPrint('Navigation to camera page successful via navigatorKey');
      } else if (mounted) {
        // Fallback to context-based navigation
        if (context.mounted) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const CameraPreviewPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
          debugPrint('Navigation to camera page successful via context');
        } else {
          debugPrint('Navigation failed: context not mounted');
        }
      }
    } catch (e) {
      debugPrint('Error navigating to camera: $e');
      // Retry navigation after a short delay
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && context.mounted) {
            try {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const CameraPreviewPage()),
              );
              debugPrint('Retry navigation successful');
            } catch (e2) {
              debugPrint('Retry navigation also failed: $e2');
            }
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.grey[900]!,
              Colors.black,
              Colors.grey[900]!,
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.videocam,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Camera Monitor',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Initializing camera...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white.withValues(alpha: 0.8),
                      ),
                      strokeWidth: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CameraPreviewPage extends StatefulWidget {
  const CameraPreviewPage({super.key});

  @override
  State<CameraPreviewPage> createState() => _CameraPreviewPageState();
}

class _CameraPreviewPageState extends State<CameraPreviewPage> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _initializing = true;
  String? _error;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _initializing = true;
      _error = null;
    });

    try {
      // 1) Ask permission (check status first to avoid conflicts)
      PermissionStatus status = await Permission.camera.status;
      if (status.isDenied) {
        status = await Permission.camera.request();
      }
      if (!status.isGranted) {
        setState(() {
          _error = 'Camera permission denied. Please allow it in Settings.';
          _initializing = false;
        });
        return;
      }

      // 2) Load cameras
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _error = 'No cameras found on this device/emulator.';
          _initializing = false;
        });
        return;
      }

      // 3) Init controller (default back camera if possible)
      final back = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await controller.initialize();
      if (!mounted) {
        // If widget was disposed during initialization, dispose the controller
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _initializing = false;
        _isPaused = false; // Camera is now ready, clear paused state
      });
      debugPrint('Camera initialized successfully');
    } catch (e) {
      setState(() {
        _error = 'Init error: $e';
        _initializing = false;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    final controller = _controller;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // Pause camera when app goes to background to prevent FlutterJNI errors
        if (!_isPaused && mounted && controller != null && controller.value.isInitialized) {
          _isPaused = true;
          // Dispose camera asynchronously to prevent frame processing when FlutterJNI is detached
          Future.microtask(() async {
            try {
              // Stop any image streams if running
              if (controller.value.isStreamingImages) {
                await controller.stopImageStream();
              }
            } catch (e) {
              debugPrint('Error stopping image stream: $e');
            }
            // Dispose camera to prevent frame processing when FlutterJNI is detached
            try {
              await controller.dispose();
              if (mounted) {
                setState(() {
                  _controller = null;
                });
              }
              debugPrint('Camera disposed due to app lifecycle: $state');
            } catch (e) {
              debugPrint('Error disposing camera: $e');
            }
          });
        }
        break;
      case AppLifecycleState.resumed:
        // Reinitialize camera when app comes back to foreground
        // Check if we need to reinitialize (camera was disposed or is null)
        if (mounted && !_initializing) {
          if (_isPaused || _controller == null || (controller != null && !controller.value.isInitialized)) {
            debugPrint('App resumed - reinitializing camera (isPaused: $_isPaused, controller: ${_controller != null})');
            _init(); // Reinitialize camera (this will set _initializing = true)
          }
        }
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Stop any image streams before disposing
    if (_controller != null && _controller!.value.isInitialized) {
      try {
        _controller!.stopImageStream();
      } catch (e) {
        debugPrint('Error stopping image stream: $e');
      }
    }
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: _initializing
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: openAppSettings,
                            child: const Text('Open Settings'),
                          ),
                        ],
                      ),
                    ),
                  )
                    : controller == null || !controller.value.isInitialized
                    ? const Center(child: CircularProgressIndicator())
                    : GestureDetector(
                        onTap: () {
                          // Reset 15-second inactivity timer on any screen tap
                          _GlobalBrightnessControllerState.resetInactivityTimer();
                          debugPrint('Screen tap detected - resetting 15-second inactivity timer');
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Camera preview (full screen)
                            SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: MediaQuery.of(context).size.width,
                                  height: MediaQuery.of(context).size.height,
                                  child: CameraPreview(controller),
                                ),
                              ),
                            ),

                            // Overlay buttons (top layer)
                            Positioned(
                              top: MediaQuery.of(context).padding.top + 16,
                              right: 16,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _OverlayIconButton(
                                    icon: Icons.settings,
                                    tooltip: 'Settings',
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const SettingsPage(),
                                        ),
                                      );
                                    },
                                    isPrimary: true,
                                    isFirst: true,
                                  ),
                                  const SizedBox(width: 12),
                                  _OverlayIconButton(
                                    icon: Icons.refresh,
                                    tooltip: 'Re-init',
                                    onPressed: _init,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
    );
  }
}

class _OverlayIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool isPrimary;
  final bool isFirst;

  const _OverlayIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isPrimary = false,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: isPrimary ? 0.7 : 0.5),
      shape: const CircleBorder(),
      elevation: isFirst ? 4 : 2,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        splashRadius: 24,
      ),
    );
  }
}

// Schedule Model
class DaySchedule {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool enabled;

  DaySchedule({
    required this.startTime,
    required this.endTime,
    this.enabled = true,
  });

  Map<String, dynamic> toJson() => {
        'startHour': startTime.hour,
        'startMinute': startTime.minute,
        'endHour': endTime.hour,
        'endMinute': endTime.minute,
        'enabled': enabled,
      };

  factory DaySchedule.fromJson(Map<String, dynamic> json) => DaySchedule(
        startTime: TimeOfDay(
          hour: json['startHour'] ?? 8,
          minute: json['startMinute'] ?? 0,
        ),
        endTime: TimeOfDay(
          hour: json['endHour'] ?? 22,
          minute: json['endMinute'] ?? 0,
        ),
        enabled: json['enabled'] ?? true,
      );

  DaySchedule copyWith({
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? enabled,
  }) {
    return DaySchedule(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      enabled: enabled ?? this.enabled,
    );
  }
}

// Schedule Service
class ScheduleService {
  static const String _prefix = 'schedule_';
  static const String _firstRunKey = 'app_first_run_completed';

  /// Check if this is the first time the app is running
  static Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_firstRunKey);
    // If key doesn't exist (null) or is false, it's first run
    return value != true;
  }

  /// Mark that the app has been initialized (not first run anymore)
  static Future<void> markFirstRunComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstRunKey, true);
  }

  /// Initialize all schedules as disabled for first run
  static Future<void> initializeSchedulesForFirstRun() async {
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    for (final day in days) {
      final defaultSchedule = DaySchedule(
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 22, minute: 0),
        enabled: false, // Disabled by default on first run
      );
      await saveSchedule(day, defaultSchedule);
    }
    await markFirstRunComplete();
    debugPrint('Initialized all schedules as disabled for first run');
  }

  static Future<void> saveSchedule(String day, DaySchedule schedule) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix$day';
    // Store as separate values for easier access
    await prefs.setInt('${key}_startHour', schedule.startTime.hour);
    await prefs.setInt('${key}_startMinute', schedule.startTime.minute);
    await prefs.setInt('${key}_endHour', schedule.endTime.hour);
    await prefs.setInt('${key}_endMinute', schedule.endTime.minute);
    await prefs.setBool('${key}_enabled', schedule.enabled);
  }

  static Future<DaySchedule> getSchedule(String day) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix$day';
    
    if (!prefs.containsKey('${key}_startHour')) {
      // Check if this is first run - if so, return disabled schedule
      final isFirst = await isFirstRun();
      final defaultSchedule = DaySchedule(
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 22, minute: 0),
        enabled: !isFirst, // Disabled on first run, enabled otherwise
      );
      // Save the default schedule so it persists
      await saveSchedule(day, defaultSchedule);
      return defaultSchedule;
    }

    return DaySchedule(
      startTime: TimeOfDay(
        hour: prefs.getInt('${key}_startHour') ?? 8,
        minute: prefs.getInt('${key}_startMinute') ?? 0,
      ),
      endTime: TimeOfDay(
        hour: prefs.getInt('${key}_endHour') ?? 22,
        minute: prefs.getInt('${key}_endMinute') ?? 0,
      ),
      enabled: prefs.getBool('${key}_enabled') ?? true,
    );
  }

  static Future<Map<String, DaySchedule>> getAllSchedules() async {
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    final Map<String, DaySchedule> schedules = {};
    
    for (final day in days) {
      schedules[day] = await getSchedule(day);
    }
    
    return schedules;
  }
}

// Settings Page
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final Map<String, DaySchedule> _schedules = {};
  bool _loading = true;

  final List<Map<String, String>> _days = [
    {'key': 'monday', 'label': 'Monday'},
    {'key': 'tuesday', 'label': 'Tuesday'},
    {'key': 'wednesday', 'label': 'Wednesday'},
    {'key': 'thursday', 'label': 'Thursday'},
    {'key': 'friday', 'label': 'Friday'},
    {'key': 'saturday', 'label': 'Saturday'},
    {'key': 'sunday', 'label': 'Sunday'},
  ];

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }


  Future<void> _loadSchedules() async {
    final schedules = await ScheduleService.getAllSchedules();
    setState(() {
      _schedules.clear();
      _schedules.addAll(schedules);
      _loading = false;
    });
  }

  Future<void> _saveSchedule(String day, DaySchedule schedule) async {
    await ScheduleService.saveSchedule(day, schedule);
    setState(() {
      _schedules[day] = schedule;
    });
    // Reset 15-second inactivity timer when schedule is changed
    _GlobalBrightnessControllerState.resetInactivityTimer();
    debugPrint('Schedule saved for $day - resetting 15-second inactivity timer');
  }

  Future<void> _selectStartTime(String day) async {
    final schedule = _schedules[day]!;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: schedule.startTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.blue[400]!,
              onPrimary: Colors.white,
              secondary: Colors.blue[300]!,
              onSecondary: Colors.white,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
              error: Colors.red[400]!,
              onError: Colors.white,
              brightness: Brightness.dark,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: Colors.grey[900],
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.grey[900],
              dialBackgroundColor: Colors.grey[800],
              dialHandColor: Colors.blue[400]!,
              dialTextColor: Colors.white,
              entryModeIconColor: Colors.blue[400]!,
              hourMinuteColor: Colors.grey[800],
              hourMinuteTextColor: Colors.white,
              dayPeriodColor: Colors.grey[800],
              dayPeriodTextColor: Colors.white,
              dayPeriodTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
              hourMinuteTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              helpTextStyle: TextStyle(
                color: Colors.grey[400]!,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[700]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[700]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue[400]!, width: 2),
                ),
                labelStyle: TextStyle(color: Colors.grey[300]!),
                hintStyle: TextStyle(color: Colors.grey[500]!),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue[400],
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[400],
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      // Reset timer when start time is changed
      _GlobalBrightnessControllerState.resetInactivityTimer();
      debugPrint('Start time changed for $day - resetting 15-second inactivity timer');
      await _saveSchedule(day, schedule.copyWith(startTime: picked));
    }
  }

  Future<void> _selectEndTime(String day) async {
    final schedule = _schedules[day]!;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: schedule.endTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.blue[400]!,
              onPrimary: Colors.white,
              secondary: Colors.blue[300]!,
              onSecondary: Colors.white,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
              error: Colors.red[400]!,
              onError: Colors.white,
              brightness: Brightness.dark,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: Colors.grey[900],
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.grey[900],
              dialBackgroundColor: Colors.grey[800],
              dialHandColor: Colors.blue[400]!,
              dialTextColor: Colors.white,
              entryModeIconColor: Colors.blue[400]!,
              hourMinuteColor: Colors.grey[800],
              hourMinuteTextColor: Colors.white,
              dayPeriodColor: Colors.grey[800],
              dayPeriodTextColor: Colors.white,
              dayPeriodTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
              hourMinuteTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              helpTextStyle: TextStyle(
                color: Colors.grey[400]!,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[700]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[700]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue[400]!, width: 2),
                ),
                labelStyle: TextStyle(color: Colors.grey[300]!),
                hintStyle: TextStyle(color: Colors.grey[500]!),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue[400],
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[400],
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      // Reset timer when end time is changed
      _GlobalBrightnessControllerState.resetInactivityTimer();
      debugPrint('End time changed for $day - resetting 15-second inactivity timer');
      await _saveSchedule(day, schedule.copyWith(endTime: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text(
          'Display Schedule',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent, // Allow taps to pass through to child widgets
        onTap: () {
          // Reset 15-second inactivity timer on any screen tap
          _GlobalBrightnessControllerState.resetInactivityTimer();
          debugPrint('Settings page tap detected - resetting 15-second inactivity timer');
        },
        child: _loading
          ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.only(left: 12, right: 12, top: 8, bottom: 24),
                child: Column(
              children: [
                    // Day schedules - compact layout to fit all on one screen
                ...List.generate(
                  _days.length,
                  (index) {
                    final day = _days[index];
                        final scheduleKey = day['key']!;
                        final schedule = _schedules[scheduleKey];
                        
                        // Skip if schedule not loaded yet
                        if (schedule == null) {
                          return const SizedBox.shrink();
                        }
                        
                        return Expanded(
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 6),
                            color: schedule.enabled ? Colors.grey[800] : Colors.grey[850],
                            elevation: 1,
                  shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                                  // Day of week (25% width)
                            Expanded(
                                    flex: 5,
                              child: Text(
                                day['label']!,
                                      style: TextStyle(
                                        fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                        color: schedule.enabled ? Colors.white : Colors.grey[500],
                                ),
                              ),
                            ),
                                  const SizedBox(width: 8),
                                  // Toggle button (15% width)
                                  Expanded(
                                    flex: 3,
                                    child: Center(
                                      child: Transform.scale(
                                        scale: 0.7, // Make switch 70% of original size
                                        child: Switch(
                              value: schedule.enabled,
                              onChanged: (value) {
                                            // Reset timer immediately when toggle is changed
                                            _GlobalBrightnessControllerState.resetInactivityTimer();
                                            debugPrint('Toggle changed for ${day['label']} - resetting 15-second inactivity timer');
                                _saveSchedule(
                                  day['key']!,
                                  schedule.copyWith(enabled: value),
                                );
                              },
                                          activeThumbColor: Colors.blue,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                                      ),
                        ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Start time (30% width)
                              Expanded(
                                    flex: 6,
                                child: _TimeSelector(
                                      label: 'Start',
                                  time: schedule.startTime,
                                  onTap: () => _selectStartTime(day['key']!),
                                      enabled: schedule.enabled,
                                ),
                              ),
                                  const SizedBox(width: 8),
                                  // End time (30% width)
                              Expanded(
                                    flex: 6,
                                child: _TimeSelector(
                                      label: 'End',
                                  time: schedule.endTime,
                                  onTap: () => _selectEndTime(day['key']!),
                                      enabled: schedule.enabled,
                                ),
                              ),
                            ],
                          ),
                    ),
                  ),
                );
                  },
                ),
              ],
                ),
              ),
            ),
    );
  }
}

class _TimeSelector extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  final bool enabled;

  const _TimeSelector({
    required this.label,
    required this.time,
    required this.onTap,
    this.enabled = true,
  });

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
      child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
            color: enabled ? Colors.grey[700] : Colors.grey[800],
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: enabled ? Colors.grey[600]! : Colors.grey[700]!,
              width: 1,
            ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                  fontSize: 9,
                  color: enabled ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Row(
                mainAxisSize: MainAxisSize.min,
              children: [
                  Icon(
                    Icons.access_time,
                    color: enabled ? Colors.blue : Colors.grey[600],
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                Text(
                  _formatTime(time),
                    style: TextStyle(
                      fontSize: 13,
                    fontWeight: FontWeight.bold,
                      color: enabled ? Colors.white : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
          ),
        ),
      ),
    );
  }
}