import 'package:permission_handler/permission_handler.dart';

class MicrophonePermissionService {
  /// Check if microphone permission is granted
  static Future<bool> hasPermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// Request microphone permission
  /// Returns true if granted, false if denied
  static Future<bool> requestPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Check if permission is permanently denied
  static Future<bool> isPermanentlyDenied() async {
    final status = await Permission.microphone.status;
    return status.isPermanentlyDenied;
  }

  /// Open app settings (for when permission is permanently denied)
  static Future<void> openSettings() async {
    await openAppSettings();
  }
}
