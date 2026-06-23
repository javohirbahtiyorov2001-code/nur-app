import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Surah {
  final int id, verses;
  final String name, nameAr, type, meaning;

  Surah({
    required this.id,
    required this.verses,
    required this.name,
    required this.nameAr,
    required this.type,
    required this.meaning,
  });

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
    id: j['id'],
    verses: j['verses'],
    name: j['name'],
    nameAr: j['nameAr'],
    type: j['type'],
    meaning: j['meaning'],
  );
}

class QuranProvider extends ChangeNotifier {
  List<Surah> _surahs = [];
  List<Surah> _filtered = [];
  String _search = '';
  int? _lastSurahId;
  int _lastVerseIndex = 0;
  bool _loading = false;

  List<Surah> get surahs => _filtered.isEmpty && _search.isEmpty ? _surahs : _filtered;
  bool get loading => _loading;
  int? get lastSurahId => _lastSurahId;
  int get lastVerseIndex => _lastVerseIndex;

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    final json = await rootBundle.loadString('assets/data/surahs.json');
    final list = jsonDecode(json) as List;
    _surahs = list.map((e) => Surah.fromJson(e)).toList();

    final prefs = await SharedPreferences.getInstance();
    _lastSurahId = prefs.getInt('last_surah');
    _lastVerseIndex = prefs.getInt('last_verse') ?? 0;

    _loading = false;
    notifyListeners();
  }

  void search(String q) {
    _search = q;
    if (q.isEmpty) {
      _filtered = [];
    } else {
      _filtered = _surahs.where((s) =>
        s.name.toLowerCase().contains(q.toLowerCase()) ||
        s.nameAr.contains(q) ||
        s.id.toString() == q
      ).toList();
    }
    notifyListeners();
  }

  Future<void> saveProgress(int surahId, int verseIndex) async {
    _lastSurahId = surahId;
    _lastVerseIndex = verseIndex;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_surah', surahId);
    await prefs.setInt('last_verse', verseIndex);
    notifyListeners();
  }
}
