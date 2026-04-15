import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EngineRoom extends StatefulWidget {
  const EngineRoom({Key? key}) : super(key: key);

  @override
  _EngineRoomState createState() => _EngineRoomState();
}

class _EngineRoomState extends State<EngineRoom> {
  double _sensitivity = 1.0;
  bool _gridMode = true;
  final List<String> _safeWords = ["Match", "IPL", "BCCI", "Sports"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "THE ENGINE ROOM",
          style: GoogleFonts.spaceGrotesk(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("AI SENSITIVITY"),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                   Slider(
                    value: _sensitivity,
                    min: 0,
                    max: 2,
                    divisions: 2,
                    activeColor: const Color(0xFF00E5FF),
                    inactiveColor: Colors.white10,
                    onChanged: (v) => setState(() => _sensitivity = v),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildLevelLabel("LENIENT", _sensitivity == 0),
                        _buildLevelLabel("STRICT", _sensitivity == 1),
                        _buildLevelLabel("NUCLEAR", _sensitivity == 2),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            _buildSectionHeader("WHITELIST ARTIFACTS"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: <Widget>[
                ..._safeWords.map((word) => Chip(
                  backgroundColor: const Color(0xFF121212),
                  side: const BorderSide(color: Colors.white10),
                  label: Text(word, style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                  deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white38),
                  onDeleted: () => setState(() => _safeWords.remove(word)),
                )),
                ActionChip(
                  backgroundColor: const Color(0xFF00E5FF).withOpacity(0.1),
                  side: const BorderSide(color: Color(0xFF00E5FF)),
                  label: const Icon(Icons.add, size: 16, color: Color(0xFF00E5FF)),
                  onPressed: () {}, // Add logic
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            _buildSectionHeader("ADVANCED OPTICS"),
            const SizedBox(height: 10),
            _buildSettingTile(
              "GRID MODE", 
              "Aggressive image cropping specifically for Instagram/Chrome exploration.", 
              _gridMode, 
              (v) => setState(() => _gridMode = v)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1),
    );
  }

  Widget _buildLevelLabel(String label, bool active) {
    return Text(
      label,
      style: GoogleFonts.spaceGrotesk(
        color: active ? const Color(0xFF00E5FF) : Colors.white24,
        fontSize: 10,
        fontWeight: active ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildSettingTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.inter(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF00E5FF),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
