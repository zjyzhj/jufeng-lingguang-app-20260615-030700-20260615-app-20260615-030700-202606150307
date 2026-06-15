import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ToolRoomIosComplianceService {
  const ToolRoomIosComplianceService._();

  static const toolRoomAttRequestedKey = 'toolRoomHandoffLogAttRequested';
  static const int toolRoomAttRetryCap = 23;

  static Future<void> resolveToolRoomAttBeforeRunApp() async {
    if (!Platform.isIOS) {
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(toolRoomAttRequestedKey) ?? false) {
      return;
    }

    for (var toolRoomAttAttempt = 0;
        toolRoomAttAttempt < toolRoomAttRetryCap;
        toolRoomAttAttempt += 1) {
      final currentStatus =
          await AppTrackingTransparency.trackingAuthorizationStatus;
      if (currentStatus != TrackingStatus.notDetermined) {
        await preferences.setBool(toolRoomAttRequestedKey, true);
        return;
      }

      await Future<void>.delayed(const Duration(milliseconds: 200));
      final requestedStatus =
          await AppTrackingTransparency.requestTrackingAuthorization();
      if (requestedStatus != TrackingStatus.notDetermined) {
        await preferences.setBool(toolRoomAttRequestedKey, true);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
  }

  static Future<bool> requestToolRoomCameraAccess() async {
    if (!Platform.isIOS) {
      return true;
    }
    final status = await Permission.camera.request();
    return status.isGranted || status.isLimited;
  }

  static Future<bool> requestToolRoomPhotoReadAccess() async {
    if (!Platform.isIOS) {
      return true;
    }
    final status = await Permission.photos.request();
    return status.isGranted || status.isLimited;
  }

  static Future<bool> requestToolRoomPhotoAddAccess() async {
    if (!Platform.isIOS) {
      return true;
    }
    final status = await Permission.photosAddOnly.request();
    return status.isGranted || status.isLimited;
  }

  static Future<bool> requestToolRoomMicrophoneAccess() async {
    if (!Platform.isIOS) {
      return true;
    }
    final status = await Permission.microphone.request();
    return status.isGranted || status.isLimited;
  }
}
