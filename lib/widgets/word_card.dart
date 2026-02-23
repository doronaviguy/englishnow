import 'package:flutter/material.dart';
import '../models/letter_sound.dart';
import '../models/word.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';

class WordCard extends StatefulWidget {
  final dynamic item; // Can be LetterSound or PhonicsWord
  final Color color;
  final AudioService audio;
  final bool isTricky;

  const WordCard({
    super.key,
    required this.item,
    required this.color,
    required this.audio,
    this.isTricky = false,
  });

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;
  int _highlightedSound = -1;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _bounceAnim = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  bool get _isLetterSound => widget.item is LetterSound;

  void _onTapWord() {
    _bounceController.forward().then((_) => _bounceController.reverse());

    if (_isLetterSound) {
      final letter = widget.item as LetterSound;
      widget.audio.speakSound(letter.letter);
    } else {
      final word = widget.item as PhonicsWord;
      widget.audio.speakWord(word.word);
    }
  }

  void _onBlendTap() async {
    if (_isLetterSound) return;

    final word = widget.item as PhonicsWord;

    // Highlight each sound sequentially
    for (int i = 0; i < word.sounds.length; i++) {
      if (!mounted) return;
      setState(() => _highlightedSound = i);
      widget.audio.speakSound(word.sounds[i]);
      await Future.delayed(const Duration(milliseconds: 700));
    }

    // Highlight all and blend
    if (!mounted) return;
    setState(() => _highlightedSound = -1);
    await Future.delayed(const Duration(milliseconds: 300));
    widget.audio.speakWord(word.word);
  }

  void _onSoundTap(int index, String sound) {
    setState(() => _highlightedSound = index);
    widget.audio.speakSound(sound);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _highlightedSound = -1);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLetterSound) {
      return _buildLetterSoundCard(context);
    }
    return _buildWordCard(context);
  }

  Widget _buildLetterSoundCard(BuildContext context) {
    final letter = widget.item as LetterSound;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Digraph/trigraph label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'New Sound',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: widget.color,
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Main sound display
        GestureDetector(
          onTap: _onTapWord,
          child: AnimatedBuilder(
            animation: _bounceAnim,
            builder: (context, child) {
              return Transform.scale(
                scale: _bounceAnim.value,
                child: child,
              );
            },
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
                border: Border.all(color: widget.color.withOpacity(0.3), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  letter.letter,
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w800,
                    color: widget.color,
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),
        Text(
          'Tap to hear the sound',
          style: TextStyle(fontSize: 14, color: AppTheme.textLight),
        ),

        const SizedBox(height: 24),

        // Example word
        GestureDetector(
          onTap: () => widget.audio.speakWord(letter.exampleWord),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.volume_up_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  letter.exampleWord,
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
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lightbulb_outline, color: AppTheme.accentYellow, size: 20),
            const SizedBox(width: 8),
            Text(
              letter.hint,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textLight,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWordCard(BuildContext context) {
    final word = widget.item as PhonicsWord;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Tricky word badge
        if (widget.isTricky)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.accentOrange.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: AppTheme.accentOrange),
                const SizedBox(width: 6),
                Text(
                  'Tricky Word — learn by sight!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentOrange,
                  ),
                ),
              ],
            ),
          ),

        if (widget.isTricky) const SizedBox(height: 20),

        // Main word display
        GestureDetector(
          onTap: _onTapWord,
          child: AnimatedBuilder(
            animation: _bounceAnim,
            builder: (context, child) {
              return Transform.scale(
                scale: _bounceAnim.value,
                child: child,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                border: Border.all(color: widget.color.withOpacity(0.3), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  word.word,
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w800,
                    color: widget.color,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),
        Text(
          'Tap the word to hear it',
          style: TextStyle(fontSize: 14, color: AppTheme.textLight),
        ),

        const SizedBox(height: 28),

        // Sound breakdown (not for tricky words)
        if (!widget.isTricky) ...[
          Text(
            'Tap each sound:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 12),

          // Individual sounds
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: List.generate(word.sounds.length, (index) {
              final isHighlighted = _highlightedSound == index;
              return GestureDetector(
                onTap: () => _onSoundTap(index, word.sounds[index]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: isHighlighted ? widget.color : widget.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    border: Border.all(
                      color: widget.color.withOpacity(isHighlighted ? 1 : 0.3),
                      width: 2,
                    ),
                    boxShadow: isHighlighted
                        ? [
                            BoxShadow(
                              color: widget.color.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Text(
                    word.sounds[index],
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: isHighlighted ? Colors.white : widget.color,
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          // Blend button
          GestureDetector(
            onTap: _onBlendTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                  const SizedBox(width: 8),
                  const Text(
                    'Blend it!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
