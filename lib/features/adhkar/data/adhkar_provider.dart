import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/date_utils.dart';

class Dhikr {
  final String id, arabic, transliteration, translation, reference, benefit;
  final int totalCount;
  int currentCount;

  Dhikr({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
    required this.benefit,
    required this.totalCount,
    this.currentCount = 0,
  });

  bool get isDone => currentCount >= totalCount;

  factory Dhikr.fromJson(Map<String, dynamic> j) => Dhikr(
    id: j['id'],
    arabic: j['arabic'],
    transliteration: j['transliteration'],
    translation: j['translation'],
    reference: j['reference'],
    benefit: j['benefit'] ?? '',
    totalCount: j['count'],
  );
}

class AdhkarProvider extends ChangeNotifier {
  Map<String, List<Dhikr>> _adhkar = {};
  String _activeCategory = 'morning';
  bool _loading = false;

  List<Dhikr> get current => _adhkar[_activeCategory] ?? [];
  String get activeCategory => _activeCategory;
  bool get loading => _loading;

  int get completedCount => current.where((d) => d.isDone).length;
  bool get allDone => current.isNotEmpty && completedCount == current.length;

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    final json = await rootBundle.loadString('assets/data/adhkar.json');
    final data = jsonDecode(json) as Map<String, dynamic>;

    _adhkar = {
      'morning': (data['morning'] as List).map((e) => Dhikr.fromJson(e)).toList(),
      'evening': (data['evening'] as List).map((e) => Dhikr.fromJson(e)).toList(),
      'afterPrayer': (data['afterPrayer'] as List).map((e) => Dhikr.fromJson(e)).toList(),
      'sleep': (data['sleep'] as List).map((e) => Dhikr.fromJson(e)).toList(),
    };

    await _restoreProgress();
    _loading = false;
    notifyListeners();
  }

  void setCategory(String cat) {
    _activeCategory = cat;
    notifyListeners();
  }

  void tap(Dhikr dhikr) {
    if (!dhikr.isDone) {
      dhikr.currentCount++;
      _saveProgress();
      notifyListeners();
    }
  }

  void reset() {
    for (final d in current) d.currentCount = 0;
    _saveProgress();
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_activeCategory}_${NurDateUtils.todayKey()}';
    final map = {for (var d in current) d.id: d.currentCount};
    await prefs.setString(key, jsonEncode(map));
  }

  Future<void> _restoreProgress() async {
    final prefs = await SharedPreferences.getInstance();
    for (final cat in _adhkar.keys) {
      final key = '${cat}_${NurDateUtils.todayKey()}';
      final saved = prefs.getString(key);
      if (saved != null) {
        final map = jsonDecode(saved) as Map<String, dynamic>;
        for (final d in _adhkar[cat]!) {
          d.currentCount = map[d.id] ?? 0;
        }
      }
    }
  }
}
