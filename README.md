# Camera Monitor

A security camera monitoring application designed for Android tablets that provides intelligent screen scheduling and system-wide touch detection.

## 📱 Overview

Camera Monitor is a dedicated app for Android tablets that allows you to monitor security cameras with automatic screen scheduling. The app keeps your tablet powered and connected 24/7, but intelligently controls when the screen is on or off based on your custom schedule. The app works system-wide, detecting touches even when other apps are in the foreground.

## ✨ Features

### 🎥 Camera Preview
- Full-screen camera preview
- Real-time camera feed display
- Automatic camera initialization
- Refresh/re-initialize camera functionality

### ⏰ Smart Screen Scheduling
- **Daily Schedule Management**: Set different on/off times for each day of the week
- **Flexible Time Ranges**: Configure start and end times for each day
- **Enable/Disable Per Day**: Toggle schedules on or off for specific days
- **Persistent Storage**: All settings are saved and persist across app restarts
- **First-Run Setup**: All schedules are disabled on first launch to allow permission configuration

### 🔒 Screen Control
- **Schedule-Based Control**: Screen automatically turns off when outside scheduled hours
- **System-Wide Touch Detection**: Detects touches anywhere on the device (system, app, or other apps)
- **Manual Wake**: Tap anywhere on screen to wake display even outside scheduled hours
- **Auto-Off**: Screen automatically turns off after 20 seconds of inactivity (when outside schedule)
- **Background Operation**: Works continuously even when app is in the background

### 🎨 User Interface
- Modern dark theme
- Intuitive settings page
- Easy-to-use time pickers
- Clean, minimal interface
- Persistent foreground notification

## 🚀 Installation

### Prerequisites
- Android device or tablet (Android 5.0+)
- Camera permission
- Device Admin permission (for screen control)
- Overlay permission (for system-wide touch detection)
- Write Settings permission (for screen control)

### Building from Source

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd second_app
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Build the APK**
   ```bash
   flutter build apk --release
   ```

4. **Install on device**
   - Transfer the APK from `build/app/outputs/flutter-apk/app-release.apk` to your Android device
   - Enable "Install from Unknown Sources" in device settings
   - Install the APK

### Installation via APK

1. **Download the APK** - Get the latest APK file for your device

2. **Enable Unknown Sources**
   - Go to Settings > Security > Enable "Install from Unknown Sources"

3. **Install APK**
   - Transfer the APK to your Android device
   - Open the APK file and follow the installation prompts

## 🔐 Required Permissions

The app requires several Android permissions to function properly:

### 1. Camera Permission
- **Purpose**: Display camera preview
- **When Requested**: On first launch
- **How to Grant**: Allow when prompted

### 2. Device Admin Permission
- **Purpose**: Turn screen off programmatically
- **When Requested**: After app launch (with delay)
- **How to Grant**: 
  1. Tap "OK" in the permission dialog
  2. Tap "Activate" on the device admin screen
  3. Press "Back" to return to the app

### 3. Overlay Permission (Display over other apps)
- **Purpose**: Detect touches system-wide, even when other apps are open
- **When Requested**: After app launch (with delay)
- **How to Grant**:
  1. Tap "OK" in the permission dialog
  2. Toggle "Display over other apps" ON
  3. Press "Back" to return to the app

### 4. Write Settings Permission (Modify system settings)
- **Purpose**: Control screen on/off state
- **When Requested**: After app launch (with delay)
- **How to Grant**:
  1. Tap "OK" in the permission dialog
  2. Toggle "Allow modify system settings" ON
  3. Press "Back" to return to the app

### 5. Notification Permission
- **Purpose**: Show persistent notification for foreground service
- **When Requested**: On first launch
- **How to Grant**: Allow when prompted

## 📖 Usage Guide

### First Launch

1. **Launch the app** - You'll see the splash screen with "Camera Monitor" logo
2. **Grant camera permission** - Allow camera access when prompted
3. **Grant other permissions** - The app will guide you through granting Device Admin, Overlay, and Write Settings permissions
4. **Note**: All schedules are disabled on first run to allow you to configure permissions without interference
5. **Camera preview starts** - The app will automatically initialize and display the camera feed

### Setting Up Screen Schedule

1. **Open Settings**
   - Tap the **Settings icon** (⚙️) in the top-right corner of the camera preview

2. **Configure Daily Schedule**
   - For each day (Monday through Sunday):
     - **Toggle ON/OFF**: Use the switch to enable or disable scheduling for that day
     - **Set Start Time**: Tap "Start Time" to choose when the screen should turn on
     - **Set End Time**: Tap "End Time" to choose when the screen should turn off

3. **Example Schedule**
   - **Monday**: ON at 8:00 AM, OFF at 11:00 PM
   - **Tuesday**: ON at 7:00 AM, OFF at 11:30 PM
   - **Wednesday**: ON at 8:00 AM, OFF at 10:00 PM
   - *(Continue for other days as needed)*

4. **Save Settings**
   - Settings are automatically saved when you change them
   - No need to manually save

### How Screen Scheduling Works

- **Within Scheduled Hours**: 
  - Screen is fully visible and on
  - Camera preview is active
  - Normal operation

- **Outside Scheduled Hours** (when schedule is enabled):
  - Screen turns off (black overlay)
  - Camera preview continues running (tablet stays powered)
  - Any touch anywhere on the device will wake the screen
  - Screen stays on for 20 seconds after last touch
  - Screen automatically turns off after 20 seconds of inactivity

- **Manual Wake** (outside scheduled hours):
  - Tap anywhere on the screen (system, app, or other app) to wake the display
  - Display stays on for 20 seconds
  - Timer resets on any touch/interaction
  - Automatically turns off again if still outside scheduled hours

- **Schedule Disabled**:
  - Screen remains on at all times
  - No automatic screen off occurs

### Camera Controls

- **Settings Button** (⚙️): Opens the screen schedule settings page
- **Refresh Button** (🔄): Re-initializes the camera (useful if camera stops working)

## ⚙️ Settings Configuration

### Time Range Examples

**Standard Business Hours**
- Start: 8:00 AM
- End: 6:00 PM

**Extended Hours**
- Start: 7:00 AM
- End: 11:00 PM

**Overnight Coverage**
- Start: 10:00 PM
- End: 8:00 AM (next day)

### Best Practices

1. **Set Realistic Schedules**: Match your actual monitoring needs
2. **Test First**: Set a short schedule (e.g., 1 hour) to test functionality
3. **Keep Tablet Powered**: Ensure tablet stays plugged in for 24/7 operation
4. **Grant All Permissions**: The app requires all permissions to function properly
5. **First Run**: Configure permissions before enabling schedules

## 🔧 Troubleshooting

### Camera Not Working
- Tap the **Refresh button** (🔄) to re-initialize the camera
- Check camera permissions in device settings
- Restart the app if issues persist

### Screen Not Turning Off
- Verify schedule is enabled for the current day
- Check that current time is outside the scheduled range
- Ensure schedule toggle is ON for the day
- Verify Device Admin permission is granted
- Check Write Settings permission is granted

### Screen Won't Wake
- Ensure you're tapping directly on the screen
- Wait a moment and try again
- Check if schedule is disabled (screen should always be on)
- Verify Overlay permission is granted

### Touch Detection Not Working
- Verify Overlay permission ("Display over other apps") is granted
- Check that the app is running (foreground service should be active)
- Restart the app if issues persist

### Permission Errors
- If you see "App was denied access" error:
  - The app now handles permissions more gracefully
  - Permission dialogs are shown only when needed
  - Check individual permissions in Android Settings if needed

### Settings Not Saving
- Settings save automatically - no manual save needed
- If settings reset, check app storage permissions
- Try restarting the app

## 📋 Technical Details

### Requirements
- **Platform**: Android 5.0 (API 21) or higher
- **Permissions**: 
  - Camera access
  - Device Admin (BIND_DEVICE_ADMIN)
  - Overlay (SYSTEM_ALERT_WINDOW)
  - Write Settings (WRITE_SETTINGS)
  - Notifications (POST_NOTIFICATIONS)
- **Storage**: Minimal (for schedule settings)

### App Architecture

#### Flutter Components
- **Main Screen**: Camera preview with overlay controls
- **Settings Screen**: Schedule configuration interface
- **Splash Screen**: App initialization screen
- **Global Controller**: Manages screen control and scheduling

#### Android Native Components
- **MainActivity.kt**: Handles method channels for permissions and screen control
- **TouchOverlayService.kt**: System-wide touch detection service
- **ScheduleCheckService.kt**: Background schedule monitoring service
- **MyDeviceAdminReceiver.kt**: Device admin receiver for screen control

#### Key Features
- **Foreground Services**: Ensures continuous operation in background
- **Method Channels**: Flutter ↔ Android communication
- **System Overlay**: Transparent/black overlay for touch detection
- **Device Admin API**: Screen off functionality
- **Window Manager**: Screen on/off control

### Data Storage
- Schedule settings are stored locally using SharedPreferences
- No internet connection required
- All data stays on your device
- First-run flag prevents automatic screen control on initial launch

### Background Operation
- The app uses foreground services to ensure continuous operation
- Schedule checking works even when app is in background
- Touch detection works system-wide, even when other apps are open
- Persistent notification keeps the service running

## 🛠️ Development

### Project Structure
```
second_app/
├── android/
│   └── app/
│       └── src/
│           └── main/
│               ├── kotlin/com/example/second_app/
│               │   ├── MainActivity.kt
│               │   ├── TouchOverlayService.kt
│               │   ├── ScheduleCheckService.kt
│               │   └── MyDeviceAdminReceiver.kt
│               ├── res/
│               │   └── xml/
│               │       └── device_admin_receiver.xml
│               └── AndroidManifest.xml
├── lib/
│   └── main.dart
├── pubspec.yaml
└── README.md
```

### Building for Development
```bash
# Debug build
flutter run

# Release build
flutter build apk --release
```

### Key Dependencies
- `flutter`: SDK
- `camera`: Camera preview functionality
- `permission_handler`: Permission management
- `shared_preferences`: Local storage
- `flutter_local_notifications`: Foreground service notifications

## 📝 Notes

- The app is designed for dedicated tablet use (24/7 operation)
- Camera preview continues running even when screen is off
- Tablet should remain powered for continuous operation
- Schedule changes take effect immediately
- The app works system-wide, detecting touches even when other apps are open
- All schedules are disabled on first run to allow permission setup
- Screen stays on for 20 seconds after any touch when outside schedule

## 🔄 Version History

### Version 1.0.0
- Initial release
- Screen on/off scheduling
- System-wide touch detection
- Camera preview
- Daily schedule management
- Background operation support

## 📞 Support

For issues or questions:
1. Check the Troubleshooting section above
2. Review your schedule settings
3. Verify all permissions are granted
4. Check that the app is running (look for persistent notification)

## 📄 License

This project is private and not intended for public distribution.

---

**Version**: 1.0.0  
**Last Updated**: 2026  
**Platform**: Android 5.0+
