import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aurashield_mobile/main.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  double _yearsAddicted = 5;
  List<String> _selectedMotives = [];
  String _confidence = "Uncertain";
  String _partnerEmail = "";
  String _partnerPhone = "";
  bool _isLoneWolf = false;
  List<String> _lovedOnesPaths = [];
  
  // Recording states
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _audioPath;
  bool _isRecording = false;

  final List<String> _motiveOptions = [
    "Better Relationship", "Mental Clarity", "Spiritual/Faith", 
    "Self-Discipline", "Career Focus", "Cure Anxiety"
  ];
  
  final List<String> _confidenceOptions = [
    "Hopeless", "Struggling", "Uncertain", "Determined", "Unbreakable"
  ];

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);
    await prefs.setDouble('years_addicted', _yearsAddicted);
    await prefs.setString('primary_motive', _selectedMotives.join(', '));
    await prefs.setString('confidence_level', _confidence);
    await prefs.setString('partner_email', _isLoneWolf ? "LONE_WOLF" : _partnerEmail.trim());
    await prefs.setString('partner_phone', _partnerPhone.trim());
    if (_audioPath != null) {
      await prefs.setString('voice_memo_path', _audioPath!);
    }
    await prefs.setStringList('loved_ones_paths', _lovedOnesPaths);
    
    // Pass this data to Supabase metadata soon
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationContainer()),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < 6) {
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      _completeOnboarding();
    }
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await Permission.microphone.request().isGranted) {
        final dir = await getApplicationDocumentsDirectory();
        final path = '${dir.path}/voice_memo.m4a';
        
        const config = RecordConfig();
        await _audioRecorder.start(config, path: path);
        
        setState(() {
          _isRecording = true;
          _audioPath = path;
        });
      }
    } catch (e) {
      debugPrint("Recording Error: $e");
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      debugPrint("DEBUG: Recording STOPPED. Path: $path");
      if (path != null) {
        final file = File(path);
        if (file.existsSync()) {
          debugPrint("DEBUG: Voice Memo File size: ${file.lengthSync()} bytes");
          setState(() {
            _isRecording = false;
            _audioPath = path;
          });
        } else {
          debugPrint("DEBUG: Voice Memo File NOT FOUND at $path");
        }
      }
    } catch (e) {
      debugPrint("Stop Recording Error: $e");
    }
  }

  Future<void> _pickLovedOne() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _lovedOnesPaths.add(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E), // Match Dracula
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // Force button tap navigation
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                children: [
                  // Slide 0
                  _buildSlide(
                    icon: Icons.shield,
                    title: "Welcome to AuraShield",
                    content: const Text(
                      "Before we activate the impenetrable shield, we must diagnose the architecture of your addiction.",
                       textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 18)
                    ),
                  ),
                  // Slide 1
                  _buildSlide(
                    icon: Icons.history,
                    title: "History Assessment",
                    content: Column(
                      children: [
                        const Text("How many years have you been fighting this battle?", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 18)),
                        const SizedBox(height: 30),
                        Text("${_yearsAddicted.toInt()} Years", style: const TextStyle(fontSize: 40, color: Color(0xFF8BE9FD), fontWeight: FontWeight.bold)),
                        Slider(
                          value: _yearsAddicted,
                          min: 1, max: 20, divisions: 19,
                          activeColor: const Color(0xFF8BE9FD),
                          onChanged: (val) => setState(() => _yearsAddicted = val),
                        )
                      ],
                    ),
                  ),
                  // Slide 2
                  _buildSlide(
                    icon: Icons.flag,
                    title: "Primary Motives",
                    content: Column(
                      children: [
                        const Text("Why do you want to quit? Select all that apply.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 18)),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: _motiveOptions.map((motive) {
                            final isSelected = _selectedMotives.contains(motive);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedMotives.remove(motive);
                                  } else {
                                    _selectedMotives.add(motive);
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF50FA7B) : const Color(0xFF44475A),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFF6272A4)),
                                ),
                                child: Text(motive, style: TextStyle(
                                  color: isSelected ? const Color(0xFF282A36) : Colors.white,
                                  fontWeight: FontWeight.bold,
                                )),
                              ),
                            );
                          }).toList(),
                        )
                      ],
                    ),
                  ),
                  // Slide 3
                  _buildSlide(
                    icon: Icons.bolt,
                    title: "Baseline Confidence",
                    content: Column(
                      children: [
                        const Text("How confident are you right now?", style: TextStyle(color: Colors.white70, fontSize: 18), textAlign: TextAlign.center,),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: _confidenceOptions.map((conf) {
                            final isSelected = _confidence == conf;
                            return GestureDetector(
                              onTap: () => setState(() => _confidence = conf),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFF1FA8C) : const Color(0xFF44475A),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(conf, style: TextStyle(
                                  color: isSelected ? const Color(0xFF282A36) : Colors.white,
                                  fontWeight: FontWeight.bold,
                                )),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  // Slide 4: Accountability
                  _buildSlide(
                    icon: Icons.group,
                    title: "The Final Lock",
                    content: Column(
                      children: [
                        const Text("You cannot do this alone. Enter the email of a trusted partner to hold the Master Key for any app changes.", style: TextStyle(color: Colors.white70, fontSize: 18), textAlign: TextAlign.center,),
                        const SizedBox(height: 20),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: _isLoneWolf, 
                              activeColor: const Color(0xFFF1FA8C),
                              checkColor: const Color(0xFF282A36),
                              onChanged: (val) => setState((){ _isLoneWolf = val ?? false; })
                            ),
                            const Text("I am doing this alone (Lone Wolf)", style: TextStyle(color: Color(0xFFF1FA8C), fontWeight: FontWeight.bold)),
                          ]
                        ),
                        
                        if (!_isLoneWolf) ...[
                          const SizedBox(height: 20),
                          TextField(
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: "partner@email.com",
                              hintStyle: TextStyle(color: Colors.white30),
                              prefixIcon: Icon(Icons.email, color: Color(0xFFBD93F9)),
                              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFBD93F9))),
                              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF50FA7B))),
                            ),
                            onChanged: (val) => _partnerEmail = val,
                          ),
                          const SizedBox(height: 15),
                          TextField(
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: "+1 234 567 890",
                              hintStyle: TextStyle(color: Colors.white30),
                              prefixIcon: Icon(Icons.phone, color: Color(0xFFBD93F9)),
                              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFBD93F9))),
                              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF50FA7B))),
                            ),
                            onChanged: (val) => _partnerPhone = val,
                          )
                        ]
                      ],
                    ),
                  ),
                  // Slide 5: Emotional Anchors (NEW)
                  _buildSlide(
                    icon: Icons.favorite,
                    title: "Emotional Anchors",
                    content: Column(
                      children: [
                        const Text("Who are you doing this for? Add photos of loved ones or your goals to see them in moments of crisis.", style: TextStyle(color: Colors.white70, fontSize: 18), textAlign: TextAlign.center,),
                        const SizedBox(height: 20),
                        
                        _lovedOnesPaths.isEmpty 
                          ? const Text("NO PHOTOS ADDED", style: TextStyle(color: Colors.white24))
                          : SizedBox(
                              height: 100,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _lovedOnesPaths.length,
                                itemBuilder: (context, i) => Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Image.file(File(_lovedOnesPaths[i]), width: 80, height: 80, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _pickLovedOne,
                          icon: const Icon(Icons.add_a_photo, color: Colors.black),
                          label: const Text("ADD PHOTO", style: TextStyle(color: Colors.black)),
                        )
                      ],
                    ),
                  ),
                  // Slide 6: Voice Memo
                  _buildSlide(
                    icon: Icons.mic,
                    title: "The Hall of Mirrors",
                    content: Column(
                      children: [
                        const Text("Record a message to your future self. Explain why you started this. We will play it back if the shield is breached.", style: TextStyle(color: Colors.white70, fontSize: 18), textAlign: TextAlign.center,),
                        const SizedBox(height: 40),
                        
                        GestureDetector(
                          onLongPressStart: (_) => _startRecording(),
                          onLongPressEnd: (_) => _stopRecording(),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isRecording ? const Color(0xFFFF5555) : const Color(0xFFBD93F9),
                              boxShadow: [
                                if (_isRecording) BoxShadow(color: const Color(0xFFFF5555).withOpacity(0.5), blurRadius: 20, spreadRadius: 5)
                              ]
                            ),
                            child: Icon(_isRecording ? Icons.stop : Icons.mic, size: 50, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _isRecording ? "RECORDING..." : (_audioPath != null ? "RECORDING SAVED" : "HOLD TO RECORD"),
                          style: TextStyle(
                            color: _isRecording ? const Color(0xFFFF5555) : (_audioPath != null ? const Color(0xFF50FA7B) : Colors.white38),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5
                          ),
                        ),
                        
                        if (_audioPath != null) ...[
                          const SizedBox(height: 15),
                          TextButton.icon(
                            onPressed: () {
                              final player = AudioPlayer();
                              // Ensure we bypass silent mode for the test too
                              player.setAudioContext(AudioContext(
                                android: AudioContextAndroid(
                                  usageType: AndroidUsageType.alarm,
                                  contentType: AndroidContentType.sonification,
                                )
                              ));
                              player.play(DeviceFileSource(_audioPath!.replaceFirst('file://', '')));
                            },
                            icon: const Icon(Icons.play_arrow, color: Color(0xFF50FA7B)),
                            label: const Text("TEST PLAYBACK", style: TextStyle(color: Color(0xFF50FA7B))),
                          )
                        ]
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF50FA7B),
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 5,
                ),
                onPressed: _nextPage,
                child: Text(_currentPage == 6 ? "ACTIVATE SHIELD" : "CONTINUE", style: const TextStyle(fontSize: 18, color: Color(0xFF282A36), fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide({required IconData icon, required String title, required Widget content}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            Icon(icon, size: 80, color: const Color(0xFFBD93F9)),
            const SizedBox(height: 30),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.2)),
            const SizedBox(height: 20),
            content,
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
