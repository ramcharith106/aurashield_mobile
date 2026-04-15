import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/shield_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shield = Provider.of<ShieldService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("SETTINGS", style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildSettingTile(
              "Active Guard",
              "Shield is currently protecting your focus.",
              shield.isActive,
              (val) {
                if (!val) {
                  _showSpeedBumpDialog(context, shield);
                } else {
                  shield.setShieldState(true);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.lexend(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(subtitle, style: GoogleFonts.inter(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF26A69A),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  void _showSpeedBumpDialog(BuildContext context, ShieldService shield) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SpeedBumpDialog(
        onSuccess: () {
          shield.setShieldState(false);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class SpeedBumpDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  const SpeedBumpDialog({Key? key, required this.onSuccess}) : super(key: key);

  @override
  _SpeedBumpDialogState createState() => _SpeedBumpDialogState();
}

class _SpeedBumpDialogState extends State<SpeedBumpDialog> {
  int _secondsRemaining = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text("Speed Bump", style: GoogleFonts.lexend(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Why did you start this journey?",
            style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Text(
            "$_secondsRemaining",
            style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontSize: 48, fontWeight: FontWeight.bold),
          ),
          Text("Seconds of reflection required", style: GoogleFonts.inter(color: Colors.white24, fontSize: 12)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Nevermind, stay safe", style: GoogleFonts.inter(color: Colors.white54)),
        ),
        if (_secondsRemaining == 0)
          ElevatedButton(
            onPressed: widget.onSuccess,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF26A69A)),
            child: const Text("Confirm Disable", style: TextStyle(color: Colors.black)),
          ),
      ],
    );
  }
}
