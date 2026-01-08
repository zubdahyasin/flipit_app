import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard.dart'; 
import 'createdeck.dart'; 
import 'welcomescreen.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  //to handle dynamic user data refreshes
  User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _refreshUser();
  }

  // Forces Firebase to fetch the latest profile data (like displayName)
  Future<void> _refreshUser() async {
    await currentUser?.reload();
    setState(() {
      currentUser = FirebaseAuth.instance.currentUser;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "My Profile",
          style: TextStyle(color: Color(0xFF1A0B6B), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Center(
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Color(0xFF03A9F4),
              child: Icon(Icons.person, size: 80, color: Colors.white),
            ),
          ),
          const SizedBox(height: 15),
          // Displays the updated Name from Auth
          Text(
            (currentUser?.displayName != null && currentUser!.displayName!.isNotEmpty)
                ? currentUser!.displayName!
                : "User Name",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A0B6B),
            ),
          ),
          Text(
            currentUser?.email ?? "email@gmail.com",
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 30),
          const Divider(indent: 40, endIndent: 40, thickness: 1),
          const SizedBox(height: 20),

          // Real-time Deck and Card counts
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('decks')
                .where('userId', isEqualTo: currentUser?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              int deckCount = 0;
              int cardCount = 0;

              if (snapshot.hasData) {
                deckCount = snapshot.data!.docs.length;
                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final cards = data['cards'] as List? ?? [];
                  cardCount += cards.length;
                }
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatColumn(cardCount.toString(), "Cards"),
                  _buildStatColumn(deckCount.toString(), "Decks"),
                ],
              );
            },
          ),

          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 50),
            child: OutlinedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                    (route) => false,
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              ),
              child: const Text("Log out", style: TextStyle(color: Colors.red, fontSize: 16)),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildCustomBottomNav(),
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A0B6B),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 16, color: Colors.black54),
        ),
      ],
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
                  _navItem(Icons.home, "Home", () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const DashboardScreen()),
                    );
                  }),
                  const SizedBox(width: 40),
                  _navItem(Icons.person, "Profile", () {}),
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
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}