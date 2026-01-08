import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import '../model/deck_model.dart';

class CreateDeckScreen extends StatefulWidget {
  final Function(Deck) onSave;
  const CreateDeckScreen({super.key, required this.onSave});

  @override
  State<CreateDeckScreen> createState() => _CreateDeckScreenState();
}

class _CreateDeckScreenState extends State<CreateDeckScreen> {
  final _subjectController = TextEditingController(); 
  final _branchController = TextEditingController();  
  final _countController = TextEditingController();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();

  // Logic to save the deck and its first card to Firestore
  Future<void> _saveToFirebase(Deck newDeck) async {
    try {
      final db = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) throw Exception("User not logged in");

      // We save the first card inside the deck document so it shows up 
      // immediately in the Subject Screen and Recents list.
      await db.collection('decks').add({
        'userId': user.uid, // Required for Dashboard Stats & Subject Filter
        'category': _subjectController.text.trim(),
        'title': _branchController.text.trim(),
        'cardsCount': _countController.text.trim(),
        'lastOpened': FieldValue.serverTimestamp(), // Required for "Recents" sorting
        'createdAt': FieldValue.serverTimestamp(),
        'cards': [
          {
            'question': _questionController.text.trim(),
            'answer': _answerController.text.trim(),
          }
        ],
      });
    } catch (e) {
      debugPrint("Firebase Error: $e");
      rethrow; 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B80A4),
      body: SafeArea(
        child: Column(
          children: [
            // Header with Back Button
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Color(0xFF1A0B6B),
                    child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: TextField(
                          controller: _subjectController,
                          textAlign: TextAlign.center,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            hintText: "Subject Name",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1A0B6B), width: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildLabel("Branch:"),
                      _buildField(_branchController, 1, isNumeric: false, action: TextInputAction.next),
                      _buildLabel("No. of cards:"),
                      _buildField(_countController, 1, isNumeric: true, action: TextInputAction.next),
                      _buildLabel("Question:"),
                      _buildField(_questionController, 3, isNumeric: false, action: TextInputAction.next),
                      _buildLabel("Answer:"),
                      _buildField(_answerController, 4, isNumeric: false, action: TextInputAction.done),
                    ],
                  ),
                ),
              ),
            ),
            // Action Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A0B6B),
                  minimumSize: const Size(250, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () async {
                  if (_subjectController.text.isNotEmpty && _branchController.text.isNotEmpty) {
                    // Show loading indicator
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      final newDeck = Deck(
                        category: _subjectController.text,
                        title: _branchController.text,
                        cardsCount: _countController.text,
                        cards: [Flashcard(question: _questionController.text, answer: _answerController.text)],
                      );

                      // 1. Save to Firebase
                      await _saveToFirebase(newDeck); 
                      
                      if (mounted) {
                        // 2. Remove loading dialog
                        Navigator.pop(context); 
                        // 3. Trigger local update
                        widget.onSave(newDeck); 
                        // 4. Smoothly back to Dashboard
                        Navigator.of(context).pop(); 
                      }
                    } catch (e) {
                      if (mounted) Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error saving: $e")),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")),
                    );
                  }
                },
                child: const Text("Done", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UI Helpers
  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(top: 15, bottom: 5),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );

  Widget _buildField(TextEditingController controller, int lines, {required bool isNumeric, required TextInputAction action}) => TextField(
        controller: controller,
        maxLines: lines,
        textInputAction: action,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.multiline,
        inputFormatters: isNumeric 
            ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)] 
            : null,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          contentPadding: const EdgeInsets.all(12),
        ),
      );
}