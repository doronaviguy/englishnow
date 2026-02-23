import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/section.dart';
import '../models/letter_sound.dart';
import '../providers/progress_provider.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/letter_card.dart';
import 'quiz_screen.dart';

class LetterLearningScreen extends StatefulWidget {
  final Section section;

  const LetterLearningScreen({super.key, required this.section});

  @override
  State<LetterLearningScreen> createState() => _LetterLearningScreenState();
}

class _LetterLearningScreenState extends State<LetterLearningScreen> {
  late PageController _pageController;
  final AudioService _audio = AudioService();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final progress = context.read<ProgressProvider>();
    _currentIndex = progress.getSectionProgress(widget.section.id);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _audio.stop();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    final progress = context.read<ProgressProvider>();
    progress.setSectionProgress(widget.section.id, index);
    progress.markItemCompleted(widget.section.id, widget.section.letters[index].id);
  }

  void _goToNext() {
    if (_currentIndex < widget.section.letters.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Go to quiz
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => QuizScreen(section: widget.section),
        ),
      );
    }
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final letters = widget.section.letters;
    final isCapitals = widget.section.type == SectionType.capitalLetters;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.section.title),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1} / ${letters.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / letters.length,
                backgroundColor: widget.section.color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(widget.section.color),
                minHeight: 8,
              ),
            ),
          ),

          // Letter cards
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: letters.length,
              itemBuilder: (context, index) {
                final letter = letters[index];
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: LetterCard(
                    letter: letter,
                    color: widget.section.color,
                    showCapital: isCapitals,
                    audio: _audio,
                  ),
                );
              },
            ),
          ),

          // Navigation buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Row(
              children: [
                // Previous button
                if (_currentIndex > 0)
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: _goToPrevious,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Back'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.section.color,
                          side: BorderSide(color: widget.section.color, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),

                const SizedBox(width: 16),

                // Next button
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _goToNext,
                      icon: Icon(
                        _currentIndex == letters.length - 1
                            ? Icons.quiz_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _currentIndex == letters.length - 1 ? 'Take Quiz!' : 'Next',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.section.color,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: widget.section.color.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
