import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/section.dart';
import '../providers/progress_provider.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/word_card.dart';
import 'quiz_screen.dart';

class WordLearningScreen extends StatefulWidget {
  final Section section;

  const WordLearningScreen({super.key, required this.section});

  @override
  State<WordLearningScreen> createState() => _WordLearningScreenState();
}

class _WordLearningScreenState extends State<WordLearningScreen> {
  late PageController _pageController;
  final AudioService _audio = AudioService();
  int _currentIndex = 0;

  List<dynamic> get _items {
    // For digraphs, show letters first, then words
    if (widget.section.type == SectionType.digraphs ||
        widget.section.type == SectionType.trigraphs) {
      return [...widget.section.letters, ...widget.section.words];
    }
    return widget.section.words;
  }

  @override
  void initState() {
    super.initState();
    final progress = context.read<ProgressProvider>();
    _currentIndex = progress.getSectionProgress(widget.section.id);
    if (_currentIndex >= _items.length) _currentIndex = 0;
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
  }

  void _goToNext() {
    if (_currentIndex < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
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
    final items = _items;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.section.title),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1} / ${items.length}',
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
                value: (_currentIndex + 1) / items.length,
                backgroundColor: widget.section.color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(widget.section.color),
                minHeight: 8,
              ),
            ),
          ),

          // Content
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: WordCard(
                    item: item,
                    color: widget.section.color,
                    audio: _audio,
                    isTricky: widget.section.type == SectionType.trickyWords,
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

                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _goToNext,
                      icon: Icon(
                        _currentIndex == items.length - 1
                            ? Icons.quiz_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _currentIndex == items.length - 1 ? 'Take Quiz!' : 'Next',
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
