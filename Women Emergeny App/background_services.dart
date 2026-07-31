import 'dart:async';
import 'dart:ui';

import 'package:location/location.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:shake/shake.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telephony/telephony.dart';
import 'package:vibration/vibration.dart';
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  Location locationService = Location();
  LocationData? currentLocation;

  bool _serviceEnabled;
  PermissionStatus _permissionGranted;

  _serviceEnabled = await locationService.serviceEnabled();
  if (!_serviceEnabled) {
    _serviceEnabled = await locationService.requestService();
  }

  _permissionGranted = await locationService.hasPermission();
  if (_permissionGranted == PermissionStatus.denied) {
    _permissionGranted = await locationService.requestPermission();
  }

  try {
    await locationService.enableBackgroundMode(enable: true);
  } catch (e) {
    debugPrint(e.toString());
  }

  locationService.onLocationChanged.listen((LocationData location) {
    currentLocation = location;

    if (location.latitude != null && location.longitude != null) {
      prefs.setStringList(
        "location",
        [
          location.latitude.toString(),
          location.longitude.toString(),
        ],
      );
    }
  });

  String screenShake = "Be strong, We are with you!";

  ShakeDetector.autoStart(
    shakeThresholdGravity: 7,
    onPhoneShake: (ShakeEvent event) {
      handlePhoneShake(currentLocation, screenShake);
    },
  );

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  Timer.periodic(const Duration(seconds: 1), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        service.setForegroundNotificationInfo(
          title: "Safe Shake activated!",
          content: screenShake,
        );
      }
    }

    service.invoke(
      'update',
      {
        "current_date": DateTime.now().toIso8601String(),
      },
    );
  });
}

Future<void> handlePhoneShake(
    LocationData? currentLocation,
    String screenShake,
    ) async {
  try {
    debugPrint("Phone Shake Detected");

    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      bool? hasCustom = await Vibration.hasCustomVibrationsSupport();
      if (hasCustom == true) {
        Vibration.vibrate(duration: 1000);
      } else {
        Vibration.vibrate();
        await Future.delayed(const Duration(milliseconds: 500));
        Vibration.vibrate();
      }
    }

    String link = '';

    if (currentLocation != null &&
        currentLocation.latitude != null &&
        currentLocation.longitude != null) {
      final double lat = currentLocation.latitude!;
      final double lng = currentLocation.longitude!;

      link = "http://maps.google.com/?q=$lat,$lng";
    } else {
      link = "Location not currently available";
    }

    final prefs = await SharedPreferences.getInstance();

    final List<String> numbers = prefs.getStringList("numbers") ?? [];

    if (numbers.isEmpty) {
      screenShake = "No contacts found, Please call 15 ASAP.";
      debugPrint("No contacts found");
      return;
    }

    for (final number in numbers) {
      Telephony.backgroundInstance.sendSms(
        to: number,
        message: "Help Me! Track me here.\n$link",
      );
    }

    await prefs.setBool("alerted", true);

    screenShake = "SOS alert Sent! Help is on the way.";

    debugPrint("SOS sent successfully");
  } on PlatformException catch (e) {
    if (e.code == 'PERMISSION_DENIED') {
      debugPrint('Please grant SMS permission');
    }

    if (e.code == 'PERMISSION_DENIED_NEVER_ASK') {
      debugPrint(
        'Permission denied permanently. Enable it from settings.',
      );
    }
  } catch (e) {
    debugPrint("Shake Error: $e");
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final String? contact = inputData?['contact'];

    final prefs = await SharedPreferences.getInstance();

    final List<String>? location = prefs.getStringList("location");

    if (contact != null && location != null && location.length >= 2) {
      final String link =
          "http://maps.google.com/?q=${location[0]},${location[1]}";

      Telephony.backgroundInstance.sendSms(
        to: contact,
        message: "I am on my way! Track me here.\n$link",
      );
    }

    return Future.value(true);
  });
}