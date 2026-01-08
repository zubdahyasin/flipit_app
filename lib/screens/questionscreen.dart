import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'dart:math';
import '../model/deck_model.dart';

class QuestionScreen extends StatefulWidget {
  final String subjectTitle;
  final List<Flashcard> cards;
  final Function(Flashcard) onAddCard;

  const QuestionScreen({
    super.key,
    required this.subjectTitle,
    required this.cards,
    required this.onAddCard,
  });

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int _currentIndex = 0;
  bool _isFlipped = false;

  void _nextCard() {
    if (_currentIndex < widget.cards.length - 1) {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
    }
  }

  void _prevCard() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _isFlipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF1B80A4),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Empty Deck", style: TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 20),
              _buildCircularActionIcon(Icons.add, () => _showAddCardDialog(context)),
            ],
          ),
        ),
      );
    }

    final currentCard = widget.cards[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF1B80A4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircularActionIcon(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                  _buildCircularActionIcon(Icons.add, () => _showAddCardDialog(context)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                widget.subjectTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 50),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: () => setState(() => _isFlipped = !_isFlipped),
                  child: TweenAnimationBuilder(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                    tween: Tween<double>(begin: 0, end: _isFlipped ? pi : 0),
                    builder: (context, double value, child) {
                      final isBack = value > pi / 2;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(value),
                        child: Container(
                          width: 320,
                          height: 450,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(5, 15))
                            ],
                          ),
                          child: isBack
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.rotationY(pi),
                                  child: _buildCardSideContent("${_currentIndex + 1}", currentCard.answer, "Answer"),
                                )
                              : _buildCardSideContent("${_currentIndex + 1}", currentCard.question, "Question"),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1A0B6B),
                borderRadius: BorderRadius.circular(45),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavIcon(Icons.arrow_back_ios_new, _currentIndex > 0 ? _prevCard : null),
                  GestureDetector(
                    onTap: () => setState(() => _isFlipped = !_isFlipped),
                    child: const Text(
                      "FLIP",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildNavIcon(Icons.arrow_forward_ios, _currentIndex < widget.cards.length - 1 ? _nextCard : null),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardSideContent(String number, String content, String sideLabel) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                number,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
              ),
              Text(
                sideLabel,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF03A9F4)),
              ),
              GestureDetector(
                onTap: () => _editCardDialog(context),
                child: const Icon(Icons.edit, color: Colors.black, size: 24),
              ),
            ],
          ),
          const Spacer(),
          Text(
            content,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  void _editCardDialog(BuildContext context) {
    final currentCard = widget.cards[_currentIndex];
    final controller = TextEditingController(text: _isFlipped ? currentCard.answer : currentCard.question);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit ${_isFlipped ? 'Answer' : 'Question'}"),
        content: TextField(controller: controller, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              setState(() {
                if (_isFlipped) {
                  currentCard.answer = controller.text;
                } else {
                  currentCard.question = controller.text;
                }
              });

              // Trigger background update
              FirebaseFirestore.instance
                  .collection('decks')
                  .where('title', isEqualTo: widget.subjectTitle)
                  .get()
                  .then((snapshot) {
                if (snapshot.docs.isNotEmpty) {
                  snapshot.docs.first.reference.update({
                    'cards': widget.cards.map((c) => c.toMap()).toList()
                  });
                }
              });

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularActionIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(color: Color(0xFF1A0B6B), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, VoidCallback? onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(
          icon,
          color: onTap == null ? Colors.grey : const Color(0xFF1A0B6B),
          size: 20
        ),
      ),
    );
  }

  void _showAddCardDialog(BuildContext context) {
    final qController = TextEditingController();
    final aController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Flashcard"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qController, decoration: const InputDecoration(hintText: "Enter Question")),
            TextField(controller: aController, decoration: const InputDecoration(hintText: "Enter Answer")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              if (qController.text.isNotEmpty && aController.text.isNotEmpty) {
                final newCard = Flashcard(question: qController.text, answer: aController.text);
                
                // 1. Immediately update local UI
                setState(() {
                  widget.cards.add(newCard);
                });
                
                // 2. Notify parent listener (SubjectScreen)
                widget.onAddCard(newCard);
                
                // 3. Close dialog immediately
                Navigator.pop(context);
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }
}