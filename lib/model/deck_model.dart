class Flashcard {
  String question;
  String answer;

  Flashcard({required this.question, required this.answer});

  Map<String, dynamic> toMap() {
    return {'question': question, 'answer': answer};
  }
}

class Deck {
  final String category;
  final String title;
  final String cardsCount;
  final List<Flashcard> cards;

  Deck({
    required this.category, 
    required this.title, 
    required this.cardsCount,
    required this.cards,
  });
}