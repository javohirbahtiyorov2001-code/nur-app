import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/prayer_service.dart';
import '../../../core/services/notification_service.dart';

class PrayerProvider extends ChangeNotifier {
  PrayerTimes? _prayerTimes;
  Position? _position;
  bool _loading = false;
  String? _error;

  PrayerTimes? get prayerTimes => _prayerTimes;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadPrayerTimes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _position = await PrayerService.getLocation();
      if (_position == null) {
        // Default to Mecca if no location
        _position = Position(
          latitude: 21.3891, longitude: 39.8579,
          timestamp: DateTime.now(), accuracy: 0,
          altitude: 0, heading: 0, speed: 0, speedAccuracy: 0,
          altitudeAccuracy: 0, headingAccuracy: 0,
        );
      }

      final methodStr = await PrayerService.getSavedCalcMethod();
      final method = PrayerService.methodFromString(methodStr);

      _prayerTimes = PrayerService.getPrayerTimes(
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        method: method,
      );

      await _scheduleNotifications();
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> _scheduleNotifications() async {
    if (_prayerTimes == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('notifications_enabled') ?? true)) return;

    await NotificationService.cancelAll();
    final prayers = [
      ('Fajr', _prayerTimes!.fajr),
      ('Dhuhr', _prayerTimes!.dhuhr),
      ('Asr', _prayerTimes!.asr),
      ('Maghrib', _prayerTimes!.maghrib),
      ('Isha', _prayerTimes!.isha),
    ];
    for (int i = 0; i < prayers.length; i++) {
      await NotificationService.schedulePrayerNotification(
        id: i + 1,
        prayerName: prayers[i].$1,
        time: prayers[i].$2,
      );
    }
  }

  String get nextPrayerName =>
      _prayerTimes != null ? PrayerService.getNextPrayerName(_prayerTimes!) : '—';

  Duration get timeUntilNext =>
      _prayerTimes != null ? PrayerService.timeUntilNextPrayer(_prayerTimes!) : Duration.zero;
}
