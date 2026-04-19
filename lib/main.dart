import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'firebase_options.dart';
import 'models/mood_entry.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mood Tracker Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF1E293B),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.collectionGroup('moods').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          
          // Group by user ID and find the latest mood
          final Map<String, MoodEntry> latestMoods = {};
          
          for (var doc in docs) {
            try {
              final data = doc.data() as Map<String, dynamic>;
              final userId = doc.reference.parent.parent?.id ?? 'Unknown User';
              
              final entry = MoodEntry(
                mood: MoodType.values[data['mood'] as int],
                timestamp: DateTime.parse(data['timestamp'] as String),
                userId: userId,
              );

              if (!latestMoods.containsKey(userId)) {
                latestMoods[userId] = entry;
              } else {
                if (entry.timestamp.isAfter(latestMoods[userId]!.timestamp)) {
                  latestMoods[userId] = entry;
                }
              }
            } catch (e) {
              // Ignore malformed entries
            }
          }

          final userIds = latestMoods.keys.toList();
          userIds.sort((a, b) => latestMoods[b]!.timestamp.compareTo(latestMoods[a]!.timestamp));
          
          if (userIds.isEmpty) {
            return const Center(
              child: Text(
                'No user data found yet.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Global Realtime Moods',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Monitoring ${userIds.length} users in realtime.',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 32),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 400,
                      childAspectRatio: 3 / 1.5,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: userIds.length,
                    itemBuilder: (context, index) {
                      final userId = userIds[index];
                      final entry = latestMoods[userId]!;
                      
                      return _buildUserCard(userId, entry);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(String userId, MoodEntry entry) {
    Color cardBorder;
    switch (entry.mood) {
      case MoodType.great:
        cardBorder = Colors.green;
        break;
      case MoodType.good:
        cardBorder = Colors.lightGreen;
        break;
      case MoodType.okay:
        cardBorder = Colors.yellow;
        break;
      case MoodType.bad:
        cardBorder = Colors.orange;
        break;
      case MoodType.terrible:
        cardBorder = Colors.red;
        break;
    }

    final formattedDate = DateFormat('MMM d, yyyy • h:mm a').format(entry.timestamp);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorder.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: cardBorder.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: cardBorder.withOpacity(0.2),
                child: const Icon(Icons.person, color: Colors.white70),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User',
                      style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    ),
                    Text(
                      userId,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last Updated',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    entry.mood.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  Text(
                    entry.mood.label,
                    style: TextStyle(
                      fontSize: 14,
                      color: cardBorder,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}
