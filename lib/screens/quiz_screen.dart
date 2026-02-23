import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/section.dart';
import '../models/quiz_question.dart';
import '../providers/progress_provider.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import 'section_complete_screen.dart';

class QuizScreen extends StatefulWidget {
  final Section section;

  const QuizScreen({super.key, required this.section});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  int _currentQuestion = 0;
  int _score = 0;
  String? _selectedAnswer;
  bool _answered = false;
  final AudioService _audio = AudioService();

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _audio.stop();
    super.dispose();
  }

  QuizQuestion get _question => widget.section.quiz[_currentQuestion];

  void _selectAnswer(String answer) {
    if (_answered) return;

    setState(() {
      _selectedAnswer = answer;
      _answered = true;
    });

    if (answer == _question.correctAnswer) {
      _score++;
      _audio.speakEncouragement();
    } else {
      _shakeController.forward().then((_) => _shakeController.reset());
    }

    // Auto advance after delay
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_currentQuestion < widget.section.quiz.length - 1) {
        setState(() {
          _currentQuestion++;
          _selectedAnswer = null;
          _answered = false;
        });
      } else {
        _finishQuiz();
      }
    });
  }

  void _finishQuiz() {
    final progress = context.read<ProgressProvider>();
    progress.saveQuizScore(widget.section.id, _score, widget.section.quiz.length);
    progress.markSectionCompleted(widget.section.id);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SectionCompleteScreen(
          section: widget.section,
          score: _score,
          total: widget.section.quiz.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.section.title} Quiz'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Progress
            Row(
              children: [
                Text(
                  'Question ${_currentQuestion + 1} of ${widget.section.quiz.length}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textLight,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: AppTheme.starYellow, size: 24),
                    const SizedBox(width: 4),
                    Text(
                      '$_score',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.starYellow,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_currentQuestion + 1) / widget.section.quiz.length,
                backgroundColor: widget.section.color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(widget.section.color),
                minHeight: 8,
              ),
            ),

            const SizedBox(height: 40),

            // Question
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    _shakeAnimation.value * (_shakeController.status == AnimationStatus.forward ? 1 : -1),
                    0,
                  ),
                  child: child,
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: widget.section.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(
                    color: widget.section.color.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.help_outline_rounded,
                      size: 40,
                      color: widget.section.color,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _question.question,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Answer options
            Expanded(
              child: ListView.builder(
                itemCount: _question.options.length,
                itemBuilder: (context, index) {
                  final option = _question.options[index];
                  final isSelected = _selectedAnswer == option;
                  final isCorrect = option == _question.correctAnswer;

                  Color bgColor;
                  Color borderColor;
                  Color textColor;

                  if (!_answered) {
                    bgColor = Colors.white;
                    borderColor = Colors.grey.shade300;
                    textColor = AppTheme.textDark;
                  } else if (isCorrect) {
                    bgColor = AppTheme.correctGreen.withOpacity(0.15);
                    borderColor = AppTheme.correctGreen;
                    textColor = AppTheme.correctGreen;
                  } else if (isSelected && !isCorrect) {
                    bgColor = AppTheme.incorrectRed.withOpacity(0.15);
                    borderColor = AppTheme.incorrectRed;
                    textColor = AppTheme.incorrectRed;
                  } else {
                    bgColor = Colors.white;
                    borderColor = Colors.grey.shade200;
                    textColor = AppTheme.textLight;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () => _selectAnswer(option),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          border: Border.all(color: borderColor, width: 2),
                          boxShadow: [
                            if (!_answered)
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _answered && isCorrect
                                    ? AppTheme.correctGreen
                                    : _answered && isSelected && !isCorrect
                                        ? AppTheme.incorrectRed
                                        : widget.section.color.withOpacity(0.15),
                              ),
                              child: Center(
                                child: _answered && (isCorrect || isSelected)
                                    ? Icon(
                                        isCorrect ? Icons.check : Icons.close,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : Text(
                                        String.fromCharCode(65 + index), // A, B, C, D
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: widget.section.color,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
