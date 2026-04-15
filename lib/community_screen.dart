import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }

  Future<void> _fetchLeaderboard() async {
    try {
      final response = await supabase
          .from('streaks')
          .select('user_id, streak_start')
          .order('streak_start', ascending: true) // Those who started earlier have higher streaks
          .limit(10);
      
      setState(() {
        _leaderboard = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Leaderboard Error: $e");
      setState(() => _isLoading = false);
    }
  }

  int _calculateDays(String? start) {
    if (start == null) return 0;
    return DateTime.now().difference(DateTime.parse(start)).inDays;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: const Text('🌍 GLOBAL GUARDIANS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF50FA7B)))
        : Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  "You are not alone. Thousands are standing strong beside you right now.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                ),
              ),
              
              // THE LEADERBOARD
              Expanded(
                child: ListView.builder(
                  itemCount: _leaderboard.length,
                  itemBuilder: (context, index) {
                    final user = _leaderboard[index];
                    final days = _calculateDays(user['streak_start']);
                    final isGold = index == 0;
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF44475A),
                        borderRadius: BorderRadius.circular(15),
                        border: isGold ? Border.all(color: const Color(0xFFF1FA8C), width: 2) : null,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isGold ? const Color(0xFFF1FA8C) : const Color(0xFF6272A4),
                            child: Text("${index + 1}", style: TextStyle(color: isGold ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Guardian ${user['user_id'].toString().substring(0, 6)}",
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  index == 0 ? "🏆 Grandmaster of Discipline" : "Standing Strong",
                                  style: TextStyle(color: isGold ? const Color(0xFFF1FA8C) : Colors.white38, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text("$days DAYS", style: const TextStyle(fontSize: 20, color: Color(0xFF50FA7B), fontWeight: FontWeight.w900)),
                              const Text("STREAK", style: TextStyle(fontSize: 10, color: Colors.white30, letterSpacing: 1)),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // DAILY TIPS SECTION
              Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Color(0xFF282A36),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.tips_and_updates, color: Color(0xFF8BE9FD)),
                        SizedBox(width: 10),
                        Text("GUARDIAN TIP OF THE DAY", style: TextStyle(color: Color(0xFF8BE9FD), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "\"When you feel the urge, don't fight it directly. Acknowledge it like a passing cloud and refocus on a physical task for 5 minutes.\"",
                      style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
                    ),
                  ],
                ),
              )
            ],
          ),
    );
  }
}
