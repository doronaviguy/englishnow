class PhonicsWord {
  final String id;
  final String word;
  final List<String> sounds;
  final String imageAsset;
  final bool isTricky;

  const PhonicsWord({
    required this.id,
    required this.word,
    required this.sounds,
    this.imageAsset = '',
    this.isTricky = false,
  });

  String get displaySounds => sounds.join(' · ');
}
