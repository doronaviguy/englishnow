import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static final ProgressService _instance = ProgressService._internal();
  factory ProgressService() => _instance;
  ProgressService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Track which items within a section have been completed
  Future<void> markItemCompleted(String sectionId, String itemId) async {
    await init();
    final key = 'completed_${sectionId}_$itemId';
    await _prefs!.setBool(key, true);
  }

  bool isItemCompleted(String sectionId, String itemId) {
    final key = 'completed_${sectionId}_$itemId';
    return _prefs?.getBool(key) ?? false;
  }

  // Track how far the user has progressed in a section
  Future<void> setSectionProgress(String sectionId, int currentIndex) async {
    await init();
    final key = 'progress_$sectionId';
    final existing = _prefs!.getInt(key) ?? 0;
    if (currentIndex > existing) {
      await _prefs!.setInt(key, currentIndex);
    }
  }

  int getSectionProgress(String sectionId) {
    final key = 'progress_$sectionId';
    return _prefs?.getInt(key) ?? 0;
  }

  // Track section completion
  Future<void> markSectionCompleted(String sectionId) async {
    await init();
    final key = 'section_complete_$sectionId';
    await _prefs!.setBool(key, true);
  }

  bool isSectionCompleted(String sectionId) {
    final key = 'section_complete_$sectionId';
    return _prefs?.getBool(key) ?? false;
  }

  // Quiz scores
  Future<void> saveQuizScore(String sectionId, int score, int total) async {
    await init();
    await _prefs!.setInt('quiz_score_$sectionId', score);
    await _prefs!.setInt('quiz_total_$sectionId', total);
  }

  int getQuizScore(String sectionId) {
    return _prefs?.getInt('quiz_score_$sectionId') ?? 0;
  }

  int getQuizTotal(String sectionId) {
    return _prefs?.getInt('quiz_total_$sectionId') ?? 0;
  }

  // Overall stats
  int get totalSectionsCompleted {
    int count = 0;
    for (int i = 1; i <= 8; i++) {
      if (isSectionCompleted('section_$i')) count++;
    }
    return count;
  }

  // Reset progress
  Future<void> resetAll() async {
    await init();
    await _prefs!.clear();
  }

  Future<void> resetSection(String sectionId) async {
    await init();
    final keys = _prefs!.getKeys().where(
      (k) => k.contains(sectionId),
    );
    for (final key in keys) {
      await _prefs!.remove(key);
    }
  }
}
