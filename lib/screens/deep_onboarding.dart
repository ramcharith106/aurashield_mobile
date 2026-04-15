import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:record/record.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../main.dart';

class DeepOnboarding extends StatefulWidget {
  const DeepOnboarding({Key? key}) : super(key: key);

  @override
  _DeepOnboardingState createState() => _DeepOnboardingState();
}

class _DeepOnboardingState extends State<DeepOnboarding> {
  final PageController _pageController = PageController();
  final TextEditingController _reasonController = TextEditingController();
  
  // Audio state
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _audioPath;

  // Images state
  final ImagePicker _picker = ImagePicker();
  List<File> _selectedImages = [];

  @override
  void dispose() {
    _pageController.dispose();
    _reasonController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _toggleRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        if (_isRecording) {
          final path = await _audioRecorder.stop();
          setState(() {
            _isRecording = false;
            _audioPath = path;
          });
        } else {
          final dir = await getApplicationDocumentsDirectory();
          final path = '${dir.path}/pledge_${DateTime.now().millisecondsSinceEpoch}.m4a';
          await _audioRecorder.start(const RecordConfig(), path: path);
          setState(() {
            _isRecording = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Error recording: $e');
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((e) => File(e.path)).take(5 - _selectedImages.length));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildPage1(),
            _buildPage2(),
            _buildPage3(),
          ],
        ),
      ),
    );
  }

  Widget _buildPage1() {
    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        const SizedBox(height: 48),
        Text(
          "Phase 1: Intent",
          style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontSize: 16),
        ),
        const SizedBox(height: 16),
        Text(
          "Why are you here?",
          style: GoogleFonts.lexend(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _reasonController,
          maxLines: 5,
          style: GoogleFonts.inter(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Be brutally honest with yourself...",
            hintStyle: GoogleFonts.inter(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF1A1A1A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              if (_reasonController.text.trim().isNotEmpty) {
                _nextPage();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("You must state your reason.")),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26A69A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text("Continue", style: GoogleFonts.lexend(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildPage2() {
    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        const SizedBox(height: 48),
        Text(
          "Phase 2: Accountability",
          style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontSize: 16),
        ),
        const SizedBox(height: 16),
        Text(
          "The Audio Pledge",
          style: GoogleFonts.lexend(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Text(
          "Record a message to your future relapsing self. Remind them of the pain and the cost of weakness.",
          style: GoogleFonts.inter(color: Colors.white54, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 48),
        Center(
          child: GestureDetector(
            onTap: _toggleRecording,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isRecording ? Colors.red.withOpacity(0.2) : const Color(0xFF1A1A1A),
                border: Border.all(
                  color: _isRecording ? Colors.red : const Color(0xFF26A69A),
                  width: 4,
                ),
              ),
              child: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                color: _isRecording ? Colors.red : const Color(0xFF26A69A),
                size: 48,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _isRecording ? "Recording..." : (_audioPath != null ? "Pledge Recorded" : "Tap to Record"),
          style: GoogleFonts.inter(color: Colors.white54),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _audioPath != null ? _nextPage : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26A69A),
              disabledBackgroundColor: Colors.white10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text("Continue", style: GoogleFonts.lexend(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildPage3() {
    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        const SizedBox(height: 48),
        Text(
          "Phase 3: The Stakes",
          style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontSize: 16),
        ),
        const SizedBox(height: 16),
        Text(
          "Visual Anchors",
          style: GoogleFonts.lexend(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Text(
          "Select up to 5 photos of your family or goals. These will appear when you try to disable the shield.",
          style: GoogleFonts.inter(color: Colors.white54, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 24),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _selectedImages.length < 5 ? _selectedImages.length + 1 : _selectedImages.length,
          itemBuilder: (context, index) {
            if (index == _selectedImages.length) {
              return GestureDetector(
                onTap: _pickImages,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Center(
                    child: Icon(Icons.add_photo_alternate, color: Colors.white54, size: 48),
                  ),
                ),
              );
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(_selectedImages[index], width: double.infinity, height: 200, fit: BoxFit.cover),
              ),
            );
          },
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainShell()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26A69A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text("Initialize Shield", style: GoogleFonts.lexend(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}
