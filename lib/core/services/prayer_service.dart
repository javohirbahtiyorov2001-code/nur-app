import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class PrayerService {
  static Future<Position?> getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition();
  }

  static PrayerTimes? getPrayerTimes({
    required double latitude,
    required double longitude,
    CalculationMethod method = CalculationMethod.muslim_world_league,
  }) {
    final coords = Coordinates(latitude, longitude);
    final params = method.getParameters();
    params.madhab = Madhab.hanafi;
    return PrayerTimes.today(coords, params);
  }

  static String getNextPrayerName(PrayerTimes times) {
    final now = DateTime.now();
    if (now.isBefore(times.fajr)) return 'Fajr';
    if (now.isBefore(times.sunrise)) return 'Sunrise';
    if (now.isBefore(times.dhuhr)) return 'Dhuhr';
    if (now.isBefore(times.asr)) return 'Asr';
    if (now.isBefore(times.maghrib)) return 'Maghrib';
    if (now.isBefore(times.isha)) return 'Isha';
    return 'Fajr';
  }

  static DateTime getNextPrayerTime(PrayerTimes times) {
    final now = DateTime.now();
    if (now.isBefore(times.fajr)) return times.fajr;
    if (now.isBefore(times.sunrise)) return times.sunrise;
    if (now.isBefore(times.dhuhr)) return times.dhuhr;
    if (now.isBefore(times.asr)) return times.asr;
    if (now.isBefore(times.maghrib)) return times.maghrib;
    if (now.isBefore(times.isha)) return times.isha;
    return times.fajr.add(const Duration(days: 1));
  }

  static Duration timeUntilNextPrayer(PrayerTimes times) {
    return getNextPrayerTime(times).difference(DateTime.now());
  }

  static Future<String> getSavedCalcMethod() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyCalcMethod) ?? 'muslim_world_league';
  }

  static CalculationMethod methodFromString(String s) {
    switch (s) {
      case 'karachi': return CalculationMethod.karachi;
      case 'north_america': return CalculationMethod.north_america;
      case 'moon_sighting_committee': return CalculationMethod.moon_sighting_committee;
      case 'egyptian': return CalculationMethod.egyptian;
      case 'kuwait': return CalculationMethod.kuwait;
      case 'qatar': return CalculationMethod.qatar;
      case 'singapore': return CalculationMethod.singapore;
      default: return CalculationMethod.muslim_world_league;
    }
  }
}
