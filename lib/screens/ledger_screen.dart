import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/shield_service.dart';

class LedgerScreen extends StatelessWidget {
  const LedgerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shield = Provider.of<ShieldService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("THREAT LEDGER", style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
      ),
      body: shield.intercepts.isEmpty 
        ? Center(child: Text("All systems clear.", style: GoogleFonts.inter(color: Colors.white24)))
        : ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: shield.intercepts.length,
            itemBuilder: (context, index) {
              final item = shield.intercepts[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white.withOpacity(0.05),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.imagePath != null && item.imagePath!.isNotEmpty)
                      _buildSecureGalleryItem(item.imagePath!),
                    
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFF1A237E),
                            child: Icon(Icons.shield, color: Colors.white, size: 16),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.appName, style: GoogleFonts.lexend(color: Colors.white, fontWeight: FontWeight.bold)),
                                Text(item.reason, style: GoogleFonts.inter(color: Colors.white54, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text(
                            "${(item.aiScore * 100).toInt()}% AI",
                            style: GoogleFonts.lexend(color: const Color(0xFF26A69A), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _buildSecureGalleryItem(String path) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SizedBox(
        height: 150,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Ensure path starts correctly
            Image.file(File(path), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.white10)),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.black.withOpacity(0.2)),
            ),
            const Center(
              child: Icon(Icons.remove_red_eye_outlined, color: Colors.white24, size: 40),
            ),
          ],
        ),
      ),
    );
  }
}
