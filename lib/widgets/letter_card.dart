import 'package:flutter/material.dart';
import '../models/letter_sound.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';

class LetterCard extends StatefulWidget {
  final LetterSound letter;
  final Color color;
  final bool showCapital;
  final AudioService audio;

  const LetterCard({
    super.key,
    required this.letter,
    required this.color,
    this.showCapital = false,
    required this.audio,
  });

  @override
  State<LetterCard> createState() => _LetterCardState();
}

class _LetterCardState extends State<LetterCard> with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _bounceAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _onTapLetter() {
    _bounceController.forward().then((_) => _bounceController.reverse());
    widget.audio.speakLetter(widget.letter.letter);
  }

  void _onTapWord() {
    widget.audio.speakWord(widget.letter.exampleWord);
  }

  void _onTapHint() {
    widget.audio.speakPhrase(widget.letter.hint);
  }

  @override
  Widget build(BuildContext context) {
    final displayLetter = widget.showCapital
        ? widget.letter.uppercase
        : widget.letter.letter;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Main letter display
        GestureDetector(
          onTap: _onTapLetter,
          child: AnimatedBuilder(
            animation: _bounceAnim,
            builder: (context, child) {
              return Transform.scale(
                scale: _bounceAnim.value,
                child: child,
              );
            },
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: widget.color.withOpacity(0.3),
                  width: 3,
                ),
              ),
              child: Center(
                child: Text(
                  displayLetter,
                  style: TextStyle(
                    fontSize: 100,
                    fontWeight: FontWeight.w800,
                    color: widget.color,
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Tap to hear label
        Text(
          'Tap the letter to hear its sound',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textLight,
          ),
        ),

        const SizedBox(height: 24),

        // Capital / lowercase pair
        if (widget.showCapital)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.letter.uppercase,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: widget.color,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Icon(
                    Icons.compare_arrows,
                    color: widget.color.withOpacity(0.5),
                    size: 28,
                  ),
                ),
                Text(
                  widget.letter.letter,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: widget.color.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          )
        else
          // Lowercase + uppercase pair
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Text(
              '${widget.letter.letter}  ${widget.letter.uppercase}',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: widget.color.withOpacity(0.7),
                letterSpacing: 8,
              ),
            ),
          ),

        const SizedBox(height: 24),

        // Example word
        GestureDetector(
          onTap: _onTapWord,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.volume_up_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  widget.letter.exampleWord,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Hint
        GestureDetector(
          onTap: _onTapHint,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lightbulb_outline, color: AppTheme.accentYellow, size: 20),
              const SizedBox(width: 8),
              Text(
                widget.letter.hint,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textLight,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
