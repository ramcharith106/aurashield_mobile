import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

class VoidLockdownScreen extends StatefulWidget {
  final String audioPath;
  const VoidLockdownScreen({Key? key, this.audioPath = ''}) : super(key: key);

  @override
  _VoidLockdownScreenState createState() => _VoidLockdownScreenState();
}

class _VoidLockdownScreenState extends State<VoidLockdownScreen> {
  int _timeLeft = 30;
  Timer? _countdownTimer;
  Timer? _quoteTimer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _quoteIndex = 0;
  bool _isPlaying = false;

  final List<String> _quotes = [
    "IS THIS WHO YOU WANT TO BE?",
    "YOU ARE SURRENDERING CONTROL.",
    "A MOMENT OF WEAKNESS ERASES DAYS OF STRENGTH.",
    "WAKE UP.",
    "LOOK AT YOURSELF."
  ];

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        timer.cancel();
      }
    });

    _quoteTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _quoteIndex = (_quoteIndex + 1) % _quotes.length;
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _quoteTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (widget.audioPath.isEmpty) return;
    
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      await _audioPlayer.play(DeviceFileSource(widget.audioPath));
      setState(() => _isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _timeLeft == 0,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              const SizedBox(height: 100),
              Text(
                _quotes[_quoteIndex],
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                  color: Colors.red,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 80),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: Colors.red, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      "LOCKDOWN",
                      style: GoogleFonts.spaceMono(color: Colors.red, fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "00:${_timeLeft.toString().padLeft(2, '0')}",
                      style: GoogleFonts.spaceMono(
                        color: Colors.red,
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              if (widget.audioPath.isNotEmpty)
                GestureDetector(
                  onTap: _toggleAudio,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          "PLAY YOUR PLEDGE",
                          style: GoogleFonts.spaceMono(color: Colors.black, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 80),
              if (_timeLeft == 0)
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white54, width: 2),
                    ),
                    child: Text(
                      "RETURN",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.spaceMono(color: Colors.white54, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
