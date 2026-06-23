import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/date_utils.dart';

class Habit {
  final String id, titleEn, titleAr, titleRu, icon, category, reference, benefit;
  bool completedToday;
  int streak;

  Habit({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.titleRu,
    required this.icon,
    required this.category,
    required this.reference,
    required this.benefit,
    this.completedToday = false,
    this.streak = 0,
  });

  String title(String lang) {
    if (lang == 'ar') return titleAr;
    if (lang == 'ru') return titleRu;
    return titleEn;
  }

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
    id: j['id'],
    titleEn: j['titleEn'],
    titleAr: j['titleAr'],
    titleRu: j['titleRu'],
    icon: j['icon'],
    category: j['category'],
    reference: j['reference'],
    benefit: j['benefit'],
  );
}

class HabitsProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  bool _loading = false;

  List<Habit> get habits => _habits;
  bool get loading => _loading;
  int get completedToday => _habits.where((h) => h.completedToday).length;
  int get totalHabits => _habits.length;

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    final json = await rootBundle.loadString('assets/data/habits.json');
    final list = jsonDecode(json) as List;
    _habits = list.map((e) => Habit.fromJson(e)).toList();

    await _restoreToday();
    _loading = false;
    notifyListeners();
  }

  Future<void> toggle(Habit habit) async {
    habit.completedToday = !habit.completedToday;
    if (habit.completedToday) {
      habit.streak++;
    } else {
      if (habit.streak > 0) habit.streak--;
    }
    await _saveToday();
    notifyListeners();
  }

  Future<void> _saveToday() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'habits_${NurDateUtils.todayKey()}';
    final map = {
      for (var h in _habits)
        h.id: {'done': h.completedToday, 'streak': h.streak}
    };
    await prefs.setString(key, jsonEncode(map));
  }

  Future<void> _restoreToday() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'habits_${NurDateUtils.todayKey()}';
    final saved = prefs.getString(key);
    if (saved != null) {
      final map = jsonDecode(saved) as Map<String, dynamic>;
      for (final h in _habits) {
        final entry = map[h.id];
        if (entry != null) {
          h.completedToday = entry['done'] ?? false;
          h.streak = entry['streak'] ?? 0;
        }
      }
    }
  }
}
