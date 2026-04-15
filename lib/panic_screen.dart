import 'package:flutter/material.dart' hide CarouselController;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:aurashield_mobile/distraction_data.dart';
import 'dart:io';
import 'dart:math';

class PanicScreen extends StatefulWidget {
  const PanicScreen({super.key});

  @override
  State<PanicScreen> createState() => _PanicScreenState();
}

class _PanicScreenState extends State<PanicScreen> {
  late String _currentFact;
  late Map<String, String> _currentStory;
  String _partnerPhone = "";
  List<String> _lovedOnesPaths = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with a random fact and story immediately
    _currentFact = DistractionData.healthFacts[Random().nextInt(DistractionData.healthFacts.length)];
    _currentStory = DistractionData.motivationalStories[Random().nextInt(DistractionData.motivationalStories.length)];
    _loadPartnerData();
  }

  Future<void> _loadPartnerData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _partnerPhone = prefs.getString('partner_phone') ?? "";
      _lovedOnesPaths = prefs.getStringList('loved_ones_paths') ?? [];
    });
  }

  void _refreshContent() {
    setState(() {
      _currentFact = DistractionData.healthFacts[Random().nextInt(DistractionData.healthFacts.length)];
      _currentStory = DistractionData.motivationalStories[Random().nextInt(DistractionData.motivationalStories.length)];
    });
  }

  Future<void> _sendSos() async {
    if (_partnerPhone.isEmpty || _partnerPhone == "LONE_WOLF") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No Partner Phone Number Saved.")),
      );
      return;
    }

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: _partnerPhone,
      queryParameters: <String, String>{
        'body': "AuraShield Emergency: I'm struggling with an urge right now. Please call or message me.",
      },
    );

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch SMS app.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E), // Match Dracula
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                if (_lovedOnesPaths.isNotEmpty) ...[
                  const Text("REMEMBER WHO YOU FIGHT FOR", style: TextStyle(color: Colors.white38, fontSize: 12, letterSpacing: 1.5)),
                  const SizedBox(height: 15),
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 180.0,
                      enlargeCenterPage: true,
                      autoPlay: true,
                      aspectRatio: 16/9,
                      viewportFraction: 0.8,
                    ),
                    items: _lovedOnesPaths.map((path) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            margin: const EdgeInsets.symmetric(horizontal: 5.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              image: DecorationImage(
                                image: FileImage(File(path)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                ],

                const Icon(Icons.psychology, size: 60, color: Color(0xFF50FA7B)),
                const SizedBox(height: 10),
                const Text(
                  "BREATHE.",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 4),
                ),
                const SizedBox(height: 10),
                const Text(
                  "The urge is just a transient chemical wave.\nIt will pass in 10-15 minutes.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 40),
                
                // Fact Card
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: const Color(0xFF44475A),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 5))
                    ]
                  ),
                  child: Column(
                    children: [
                      const Text("DID YOU KNOW?", style: TextStyle(color: Color(0xFF8BE9FD), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 15),
                      Text(
                        _currentFact,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, color: Colors.white, height: 1.4),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),

                // Story Card (NEW)
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6272A4).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text("MOTIVATION STORY", style: TextStyle(color: Color(0xFFFF79C6), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 10),
                      Text(
                        _currentStory['title'] ?? "",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "by ${_currentStory['author']}",
                        style: const TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        _currentStory['content'] ?? "",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Colors.white, height: 1.4),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),

                TextButton.icon(
                  onPressed: _refreshContent,
                  icon: const Icon(Icons.refresh, color: Color(0xFF8BE9FD)),
                  label: const Text("GIVE ME MORE DISTRACTION", style: TextStyle(color: Color(0xFF8BE9FD))),
                ),
                
                const SizedBox(height: 40),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF79C6),
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                        ),
                        onPressed: _sendSos,
                        icon: const Icon(Icons.sms, color: Colors.white),
                        label: const Text("SEND SOS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF6272A4)),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("I'M OKAY NOW", style: TextStyle(color: Color(0xFF6272A4), fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
