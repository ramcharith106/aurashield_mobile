import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/shield_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    final shield = Provider.of<ShieldService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Animated Progress Nebula Background
          _buildNebula(),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: GoogleFonts.lexend(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "You are protected by AuraShield.",
                    style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 40),

                  // Glassmorphism Card: Pocket Khata Ledger
                  _buildGlassCard(
                    child: Column(
                      children: [
                        _buildStatRow("Hours Saved", "12.5 hrs", Icons.timer_outlined),
                        const Divider(color: Colors.white10, height: 32),
                        _buildStatRow("Capital Retained", "₹ 4,300", Icons.account_balance_wallet_outlined),
                      ],
                    ),
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),

                  const Spacer(),

                  // Telemetry Status
                  _buildTelemetry(shield),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildNebula() {
    return Positioned.fill(
      child: Center(
        child: Container(
          width: 500,
          height: 500,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Color(0x441A237E), // Deep Indigo with alpha
                Color(0x000A0A0A),
              ],
            ),
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 10.seconds, curve: Curves.easeInOut)
        .blur(begin: const Offset(20, 20), end: const Offset(40, 40)),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF26A69A), size: 28),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.inter(color: Colors.white54, fontSize: 14)),
            Text(value, style: GoogleFonts.lexend(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildTelemetry(ShieldService shield) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildSmallStat("Scan", "${shield.scanTime}ms"),
        _buildSmallStat("Nodes", "${shield.nodes}"),
        _buildSmallStat("Core", "${(shield.aiScore * 100).toInt()}%"),
      ],
    );
  }

  Widget _buildSmallStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.inter(color: Colors.white38, fontSize: 11, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildFAB(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        _showBreathingOverlay(context);
      },
      child: FloatingActionButton(
        onPressed: () {}, // Tap does nothing as per prompt focus on LongPress
        backgroundColor: const Color(0xFF26A69A),
        child: const Icon(Icons.spa, color: Colors.black),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true))
     .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 2.seconds);
  }

  void _showBreathingOverlay(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Breathing",
      pageBuilder: (context, _, __) {
        return Scaffold(
          backgroundColor: Colors.black.withOpacity(0.9),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Breathe with Aura", style: GoogleFonts.lexend(color: Colors.white, fontSize: 24)),
                const SizedBox(height: 100),
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF26A69A),
                    boxShadow: [BoxShadow(color: Color(0xFF26A69A), blurRadius: 40, spreadRadius: 10)],
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(1, 1), end: const Offset(4, 4), duration: 4.seconds, curve: Curves.easeInOut),
                const SizedBox(height: 150),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Release", style: GoogleFonts.inter(color: Colors.white38)),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
