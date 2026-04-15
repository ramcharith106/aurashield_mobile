import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aurashield_mobile/main.dart';

class KnowledgeScreen extends StatefulWidget {
  final bool isForced;
  const KnowledgeScreen({Key? key, this.isForced = false}) : super(key: key);

  @override
  _KnowledgeScreenState createState() => _KnowledgeScreenState();
}

class _KnowledgeScreenState extends State<KnowledgeScreen> {
  DateTime? _lastScrollTime;
  Timer? _checkTimer;
  int _activeSeconds = 0;
  int _auraCredits = 0;
  bool _isActiveReading = false;
  int _forcedTimeLeft = 30; // 30 seconds required

  @override
  void initState() {
    super.initState();
    _lastScrollTime = DateTime.now();
    _checkTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lastScrollTime != null && DateTime.now().difference(_lastScrollTime!).inSeconds <= 4) {
        if (!_isActiveReading) {
          setState(() => _isActiveReading = true);
        }
        _activeSeconds++;
        
        // Handle forced countdown
        if (widget.isForced && _forcedTimeLeft > 0) {
          setState(() => _forcedTimeLeft--);
          if (_forcedTimeLeft == 0) {
            // RELEASE THE LOCK
            auraState.setPenaltyState(false);
          }
        }

        if (_activeSeconds >= 60) {
          setState(() {
            _activeSeconds = 0;
            _auraCredits++;
          });
        }
      } else {
        if (_isActiveReading) {
          setState(() => _isActiveReading = false);
        }
      }
    });
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    _lastScrollTime = DateTime.now();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.isForced || _forcedTimeLeft == 0,
      onPopInvoked: (didPop) {
        if (!didPop && widget.isForced && _forcedTimeLeft > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("GAIN KNOWLEDGE: Completion required to exit."))
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text("KNOWLEDGE", style: GoogleFonts.lexend(color: Colors.white)),
          backgroundColor: Colors.black,
          automaticallyImplyLeading: !widget.isForced || _forcedTimeLeft == 0,
        ),
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: Column(
            children: [
              if (widget.isForced && _forcedTimeLeft > 0)
                Container(
                  width: double.infinity,
                  color: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    "READING REQUIRED: ${_forcedTimeLeft}s",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      "Credits: $_auraCredits",
                      style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontWeight: FontWeight.bold, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isActiveReading ? const Color(0xFF1A237E).withOpacity(0.5) : Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _isActiveReading ? "Status: Active Reading" : "Status: Idle - Read to earn credits",
                        style: GoogleFonts.lexend(
                          color: _isActiveReading ? const Color(0xFF26A69A) : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "The Philosophy of Self-Mastery",
                      style: GoogleFonts.lexend(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Digital discipline isn't about restriction; it's about intentionality. When you mindlessly scroll, you surrender your most valuable asset: attention.\n\n" * 10, 
                      style: GoogleFonts.lexend(color: Colors.white54, fontSize: 16, height: 1.5),
                    ),
                    if (widget.isForced && _forcedTimeLeft == 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF26A69A)),
                          onPressed: () => Navigator.pop(context),
                          child: const Text("RESUME FREEDOM", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
