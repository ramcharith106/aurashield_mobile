import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/native_bridge_service.dart';

class SentinelRing extends StatelessWidget {
  final EngineStatus status;
  final int streak;

  const SentinelRing({Key? key, required this.status, required this.streak}) : super(key: key);

  Color _getStatusColor() {
    switch (status) {
      case EngineStatus.active:
        return const Color(0xFF00E5FF); // Electric Blue
      case EngineStatus.cooling:
        return Colors.amber;
      case EngineStatus.triggered:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();
    
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer Breating Ring
        Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3), width: 2),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 2.seconds, curve: Curves.easeInOut),

        // Middle Glow Ring
        Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
            border: Border.all(color: color.withOpacity(0.5), width: 4),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 3.seconds, color: color.withOpacity(0.5)),

        // Inner Core
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF121212),
            border: Border.all(color: color, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                streak.toString(),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'SpaceGrotesk',
                ),
              ),
              Text(
                "DAYS SAFE",
                style: TextStyle(
                  fontSize: 14,
                  letterSpacing: 2,
                  color: color.withOpacity(0.8),
                  fontFamily: 'SpaceGrotesk',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
