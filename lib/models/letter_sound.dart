class LetterSound {
  final String id;
  final String letter;
  final String uppercase;
  final String sound;
  final String exampleWord;
  final String exampleImageAsset;
  final String hint;

  const LetterSound({
    required this.id,
    required this.letter,
    required this.uppercase,
    required this.sound,
    required this.exampleWord,
    this.exampleImageAsset = '',
    this.hint = '',
  });
}
