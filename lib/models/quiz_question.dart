class QuizQuestion {
  final String id;
  final String question;
  final String correctAnswer;
  final List<String> options;
  final QuizType type;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.correctAnswer,
    required this.options,
    this.type = QuizType.multipleChoice,
  });
}

enum QuizType {
  multipleChoice,
  tapTheSound,
  matchWordToImage,
  findTheLetter,
}
