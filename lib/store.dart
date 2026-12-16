import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'data.dart';

/// App state + local and cloud persistence.
class AppStore extends ChangeNotifier {
  final SharedPreferences _p;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  String target = 'es', native = 'en';
  bool onboarded = false;
  int dailyGoal = 5, todayCount = 0;

  Set<String> learned = {}, lessonsDone = {};
  List<String> quizzes = [];

  AppStore._(this._p) {
    target = _p.getString('target') ?? 'es';
    native = _p.getString('native') ?? 'en';
    onboarded = _p.getBool('onboarded') ?? false;
    dailyGoal = _p.getInt('goal') ?? 5;
    learned = (_p.getStringList('learned') ?? []).toSet();
    lessonsDone = (_p.getStringList('lessons') ?? []).toSet();
    quizzes = _p.getStringList('quizzes') ?? [];

    todayCount =
    _p.getString('day') == _today
        ? (_p.getInt('dayCount') ?? 0)
        : 0;
  }

  static Future<AppStore> load() async =>
      AppStore._(await SharedPreferences.getInstance());

  String get _today =>
      DateTime.now().toIso8601String().substring(0, 10);

  // Current user's Firestore document
  DocumentReference<Map<String, dynamic>> get _userDoc {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    return db.collection('users').doc(user.uid);
  }

  // Sync local data with Firebase
  Future<void> syncWithCloud() async {
    try {
      final doc = await _userDoc.get();

      if (doc.exists) {
        final data = doc.data()!;

        target = data['target'] ?? target;
        native = data['native'] ?? native;
        onboarded = data['onboarded'] ?? onboarded;
        dailyGoal = data['dailyGoal'] ?? dailyGoal;

        learned = (data['learned'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
            learned;

        lessonsDone = (data['lessonsDone'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
            lessonsDone;

        quizzes = (data['quizzes'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
            quizzes;

        todayCount = data['todayCount'] ?? todayCount;

        _saveLocal();
        notifyListeners();
      } else {
        await _saveToCloud();
      }

      debugPrint('Firebase sync completed successfully!');
    } catch (e) {
      debugPrint('Firebase sync error: $e');
    }
  }

  bool isLearned(String id) => learned.contains('$target:$id');

  int get learnedCount =>
      learned.where((k) => k.startsWith('$target:')).length;

  bool lessonDone(String id) =>
      lessonsDone.contains('$target:$id');

  int get lessonsDoneCount =>
      lessonsDone.where((k) => k.startsWith('$target:')).length;

  List<int> get quizPercents => quizzes
      .where((q) => q.startsWith('$target:'))
      .map((q) {
    final p = q.split(':');
    return (int.parse(p[1]) * 100 / int.parse(p[2])).round();
  }).toList();

  int get averageScore {
    final s = quizPercents;
    return s.isEmpty
        ? 0
        : (s.reduce((a, b) => a + b) / s.length).round();
  }

  void markLearned(String id) {
    if (learned.add('$target:$id')) {
      if (_p.getString('day') != _today) todayCount = 0;
      todayCount++;
      _save();
    }
  }

  void toggleLesson(Lesson l) {
    final k = '$target:${l.id}';

    if (!lessonsDone.remove(k)) {
      lessonsDone.add(k);

      for (final id in l.ids) {
        markLearned(id);
      }
    }

    _save();
  }

  void addQuiz(int correct, int total) {
    quizzes.add('$target:$correct:$total');
    _save();
  }

  void setLanguages(String t, String n) {
    target = t;
    native = n;
    onboarded = true;
    _save();
  }

  void setGoal(int g) {
    dailyGoal = g;
    _save();
  }

  void resetProgress() {
    learned.clear();
    lessonsDone.clear();
    quizzes.clear();
    todayCount = 0;
    _save();
  }

  // Save locally and on Firebase
  void _save() {
    _saveLocal();
    _saveToCloud();
    notifyListeners();
  }

  void _saveLocal() {
    _p.setString('target', target);
    _p.setString('native', native);
    _p.setBool('onboarded', onboarded);
    _p.setInt('goal', dailyGoal);
    _p.setStringList('learned', learned.toList());
    _p.setStringList('lessons', lessonsDone.toList());
    _p.setStringList('quizzes', quizzes);
    _p.setString('day', _today);
    _p.setInt('dayCount', todayCount);
  }

  Future<void> _saveToCloud() async {
    try {
      await _userDoc.set({
        'target': target,
        'native': native,
        'onboarded': onboarded,
        'dailyGoal': dailyGoal,
        'todayCount': todayCount,
        'learned': learned.toList(),
        'lessonsDone': lessonsDone.toList(),
        'quizzes': quizzes,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('Data saved to Firebase!');
    } catch (e) {
      debugPrint('Firebase save error: $e');
    }
  }
}