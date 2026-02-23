import 'package:flutter/material.dart';
import '../services/progress_service.dart';

class ProgressProvider extends ChangeNotifier {
  final ProgressService _service = ProgressService();

  Future<void> init() async {
    await _service.init();
    notifyListeners();
  }

  // Section progress
  int getSectionProgress(String sectionId) => _service.getSectionProgress(sectionId);

  Future<void> setSectionProgress(String sectionId, int index) async {
    await _service.setSectionProgress(sectionId, index);
    notifyListeners();
  }

  // Item completion
  bool isItemCompleted(String sectionId, String itemId) =>
      _service.isItemCompleted(sectionId, itemId);

  Future<void> markItemCompleted(String sectionId, String itemId) async {
    await _service.markItemCompleted(sectionId, itemId);
    notifyListeners();
  }

  // Section completion
  bool isSectionCompleted(String sectionId) => _service.isSectionCompleted(sectionId);

  Future<void> markSectionCompleted(String sectionId) async {
    await _service.markSectionCompleted(sectionId);
    notifyListeners();
  }

  // Quiz
  int getQuizScore(String sectionId) => _service.getQuizScore(sectionId);
  int getQuizTotal(String sectionId) => _service.getQuizTotal(sectionId);

  Future<void> saveQuizScore(String sectionId, int score, int total) async {
    await _service.saveQuizScore(sectionId, score, total);
    notifyListeners();
  }

  // Stats
  int get totalSectionsCompleted => _service.totalSectionsCompleted;

  // Reset
  Future<void> resetAll() async {
    await _service.resetAll();
    notifyListeners();
  }
}
