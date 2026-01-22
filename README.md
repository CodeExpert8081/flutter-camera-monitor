# Camera Monitor

A security camera monitoring application designed for Android tablets that provides intelligent display scheduling and brightness control.

## 📱 Overview

Camera Monitor is a dedicated app for Android tablets that allows you to monitor security cameras with automatic display scheduling. The app keeps your tablet powered and connected 24/7, but intelligently controls when the display is active based on your custom schedule.

## ✨ Features

### 🎥 Camera Preview
- Full-screen camera preview
- Real-time camera feed display
- Automatic camera initialization
- Refresh/re-initialize camera functionality

### ⏰ Smart Display Scheduling
- **Daily Schedule Management**: Set different on/off times for each day of the week
- **Flexible Time Ranges**: Configure start and end times for each day
- **Enable/Disable Per Day**: Toggle schedules on or off for specific days
- **Persistent Storage**: All settings are saved and persist across app restarts

### 💡 Automatic Brightness Control
- **Schedule-Based Dimming**: Automatically dims screen to 0% brightness when outside scheduled hours
- **Black Overlay**: Complete screen blackout with overlay when display should be off
- **Manual Wake**: Tap anywhere on screen to wake display even outside scheduled hours
- **Auto-Dim**: Display automatically dims after 15 seconds of inactivity (when outside schedule)

### 🎨 User Interface
- Modern dark theme
- Intuitive settings page
- Easy-to-use time pickers
- Clean, minimal interface

## 📸 Screenshots

### Splash Screen
<!-- Add screenshot of splash screen here -->
![Splash Screen](screenshots/splash_screen.png)

### Camera Preview
<!-- Add screenshot of camera preview screen here -->
![Camera Preview](screenshots/camera_preview.png)

### Settings Page
<!-- Add screenshot of settings page here -->
![Settings Page](screenshots/settings_page.png)

### Time Picker
<!-- Add screenshot of time picker dialog here -->
![Time Picker](screenshots/time_picker.png)

## 🚀 Installation

### Prerequisites
- Android device or tablet (Android 5.0+)
- Camera permission enabled

### Installation

1. **Download the APK**
   - Get the latest APK file for your device

2. **Enable Unknown Sources**
   - Go to Settings > Security > Enable "Install from Unknown Sources"

3. **Install APK**
   - Transfer the APK to your Android device
   - Open the APK file and follow the installation prompts
   - Grant camera permission when prompted

## 📖 Usage Guide

### First Launch

1. **Launch the app** - You'll see the splash screen with "Camera Monitor" logo
2. **Grant camera permission** - Allow camera access when prompted
3. **Camera preview starts** - The app will automatically initialize and display the camera feed

### Setting Up Display Schedule

1. **Open Settings**
   - Tap the **Settings icon** (⚙️) in the top-right corner of the camera preview

2. **Configure Daily Schedule**
   - For each day (Monday through Sunday):
     - **Toggle ON/OFF**: Use the switch to enable or disable scheduling for that day
     - **Set Start Time**: Tap "Start Time" to choose when the display should turn on
     - **Set End Time**: Tap "End Time" to choose when the display should turn off

3. **Example Schedule**
   - **Monday**: ON at 8:00 AM, OFF at 11:00 PM
   - **Tuesday**: ON at 7:00 AM, OFF at 11:30 PM
   - **Wednesday**: ON at 8:00 AM, OFF at 10:00 PM
   - *(Continue for other days as needed)*

4. **Save Settings**
   - Settings are automatically saved when you change them
   - No need to manually save

### How Display Scheduling Works

- **Within Scheduled Hours**: 
  - Display is fully visible
  - Brightness is at normal level
  - Camera preview is active

- **Outside Scheduled Hours** (when schedule is enabled):
  - Display brightness is set to 0%
  - Black overlay covers the screen
  - Camera preview is still running (tablet stays powered)

- **Manual Wake**:
  - Tap anywhere on the screen to wake the display
  - Display stays on for 15 seconds
  - Automatically dims again if still outside scheduled hours

- **Schedule Disabled**:
  - Display remains on at all times
  - No automatic dimming occurs

### Camera Controls

- **Settings Button** (⚙️): Opens the display schedule settings page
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
4. **Regular Updates**: Adjust schedules as your needs change

## 🔧 Troubleshooting

### Camera Not Working
- Tap the **Refresh button** (🔄) to re-initialize the camera
- Check camera permissions in device settings
- Restart the app if issues persist

### Display Not Dimming
- Verify schedule is enabled for the current day
- Check that current time is outside the scheduled range
- Ensure schedule toggle is ON for the day

### Settings Not Saving
- Settings save automatically - no manual save needed
- If settings reset, check app storage permissions
- Try restarting the app

### Screen Won't Wake
- Ensure you're tapping directly on the screen
- Wait a moment and try again
- Check if schedule is disabled (screen should always be on)

## 📋 Technical Details

### Requirements
- **Platform**: Android 5.0 (API 21) or higher
- **Permissions**: Camera access
- **Storage**: Minimal (for schedule settings)

### App Components
- **Main Screen**: Camera preview with overlay controls
- **Settings Screen**: Schedule configuration interface
- **Splash Screen**: App initialization screen

### Data Storage
- Schedule settings are stored locally on your device
- No internet connection required
- All data stays on your device

## 📝 Notes

- The app is designed for dedicated tablet use (24/7 operation)
- Camera preview continues running even when display is dimmed
- Tablet should remain powered for continuous operation
- Schedule changes take effect immediately

## 🔄 Updates

For updates and new features, rebuild the app from the latest source code.

## 📞 Support

For issues or questions:
1. Check the Troubleshooting section above
2. Review your schedule settings
3. Verify camera permissions are granted

---

**Version**: 1.0.0  
**Last Updated**: 2026
