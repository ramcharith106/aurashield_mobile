import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/native_bridge_service.dart';
import '../widgets/sentinel_ring.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CommandCenter extends StatelessWidget {
  const CommandCenter({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bridge = Provider.of<NativeBridgeService>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Text(
              "COMMAND CENTER",
              style: GoogleFonts.spaceGrotesk(
                fontSize: 18,
                letterSpacing: 4,
                color: Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            SentinelRing(
              status: bridge.status,
              streak: bridge.streak,
            ),
            const Spacer(),
            
            // Telemetry
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    _buildTelemetryRow("ENGINE STATUS", bridge.status.name.toUpperCase(), 
                      bridge.status == EngineStatus.active ? const Color(0xFF00E5FF) : Colors.red),
                    const Divider(color: Colors.white10, height: 20),
                    _buildTelemetryRow("LAST SCAN", "${bridge.lastScanSpeed}ms", Colors.white70),
                    const Divider(color: Colors.white10, height: 20),
                    _buildTelemetryRow("NODES ANALYZED", "${bridge.nodeCount}", Colors.white70),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Sigma Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: SizedBox(
                width: double.infinity,
                height: 70,
                child: ElevatedButton(
                  onPressed: () => bridge.startAbsoluteBlock(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade900,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Colors.red, width: 2),
                    ),
                    elevation: 10,
                    shadowColor: Colors.red.withOpacity(0.5),
                  ),
                  child: Text(
                    "SIGMA LOCKDOWN",
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true))
                 .shimmer(color: Colors.redAccent.withOpacity(0.5), duration: 2.seconds),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(color: valueColor, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
