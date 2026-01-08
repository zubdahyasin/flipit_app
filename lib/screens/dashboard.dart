import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/deck_model.dart';
import 'createdeck.dart';
import 'subjectscreen.dart';
import 'profilescreen.dart'; 
import 'questionscreen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 10),
              child: IconButton(
                icon: const Icon(Icons.menu, size: 32),
                onPressed: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const SubjectScreen())
                ),
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text("Dashboard", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            ),

            // Stats Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildLiveStatCard("decks", "Decks Created", const Color(0xFFE1F5FE), const Color(0xFF039BE5)),
                  const SizedBox(width: 15),
                  _buildLiveCardCountCard(), 
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(left: 20, top: 25, bottom: 10),
              child: Text("Recents", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            // Recents List - Logic updated for real-time snappiness
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('decks')
                    .where('userId', isEqualTo: userId)
                    .orderBy('lastOpened', descending: true)
                    .snapshots(includeMetadataChanges: true), // Force update on local changes
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No recent decks found.", style: TextStyle(color: Colors.grey)));
                  }
                  
                  var docs = snapshot.data!.docs;
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var data = docs[index].data() as Map<String, dynamic>;
                      return _buildRecentCard(
                        data['category'] ?? "Subject", 
                        data['title'] ?? "Topic", 
                        docs[index].id, 
                        data
                      );
                    },
                  );
                },
              ),
            ),

            _buildCustomBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveStatCard(String collectionName, String label, Color bg, Color textCol) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(collectionName)
          .where('userId', isEqualTo: userId) 
          .snapshots(),
      builder: (context, snapshot) {
        String count = snapshot.hasData ? snapshot.data!.docs.length.toString() : "0";
        return _statContainer(count, label, bg, textCol);
      },
    );
  }

  Widget _buildLiveCardCountCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('decks')
          .where('userId', isEqualTo: userId) 
          .snapshots(),
      builder: (context, snapshot) {
        int totalCards = 0;
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            List cards = (doc.data() as Map<String, dynamic>)['cards'] ?? [];
            totalCards += cards.length;
          }
        }
        return _statContainer("$totalCards", "Cards Created", const Color(0xFFB3E5FC), const Color(0xFF5E35B1));
      },
    );
  }

  Widget _statContainer(String count, String label, Color bg, Color textCol) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(count, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textCol)),
            Text(label, style: TextStyle(color: textCol, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCard(String subject, String title, String docId, Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
        List<Flashcard> cardsList = (data['cards'] as List? ?? []).map((item) => 
          Flashcard(question: item['question'], answer: item['answer'])
        ).toList();

        // Update lastOpened whenever the user clicks into a deck
        FirebaseFirestore.instance.collection('decks').doc(docId).update({
          'lastOpened': FieldValue.serverTimestamp(),
        });

        Navigator.push(context, MaterialPageRoute(
          builder: (context) => QuestionScreen(
            subjectTitle: title,
            cards: cardsList,
            onAddCard: (newCard) {
              FirebaseFirestore.instance.collection('decks').doc(docId).update({
                'cards': FieldValue.arrayUnion([newCard.toMap()])
              });
            },
          ),
        ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subject, style: const TextStyle(color: Color(0xFF03A9F4), fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 5),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomBottomNav() {
    return Container(
      padding: const EdgeInsets.only(bottom: 10, left: 15, right: 15),
      color: Colors.white,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: BottomAppBar(
              height: 75,
              color: const Color(0xFF03A9F4),
              shape: const CircularNotchedRectangle(),
              notchMargin: 8.0, 
              elevation: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(Icons.home, "Home", () {}),
                  const SizedBox(width: 40), 
                  _navItem(Icons.person, "Profile", () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                  }),
                ],
              ),
            ),
          ),
          
          Positioned(
            top: -25, 
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 6), 
              ),
              child: FloatingActionButton(
                elevation: 4,
                backgroundColor: const Color(0xFF1A0B6B),
                shape: const CircleBorder(),
                onPressed: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => CreateDeckScreen(onSave: (deck) {}))
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 35),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 2),
          Text(
            label, 
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 12, 
              fontWeight: FontWeight.w500
            )
          ),
        ],
      ),
    );
  }
}