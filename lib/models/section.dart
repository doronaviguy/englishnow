import 'package:flutter/material.dart';
import 'letter_sound.dart';
import 'word.dart';
import 'quiz_question.dart';

enum SectionType {
  letterSounds,
  blending,
  digraphs,
  trigraphs,
  trickyWords,
  capitalLetters,
}

class Section {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final SectionType type;
  final List<LetterSound> letters;
  final List<PhonicsWord> words;
  final List<QuizQuestion> quiz;
  final bool isFree;

  const Section({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.type,
    this.letters = const [],
    this.words = const [],
    this.quiz = const [],
    this.isFree = true,
  });

  int get totalItems {
    switch (type) {
      case SectionType.letterSounds:
      case SectionType.capitalLetters:
        return letters.length;
      case SectionType.blending:
      case SectionType.digraphs:
      case SectionType.trigraphs:
      case SectionType.trickyWords:
        return words.length;
    }
  }
}
