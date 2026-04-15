class Intercept {
  final DateTime timestamp;
  final String appName;
  final String reason;
  final String? imagePath;
  final double aiScore;

  Intercept({
    required this.timestamp,
    required this.appName,
    required this.reason,
    this.imagePath,
    required this.aiScore,
  });

  factory Intercept.fromMap(Map<dynamic, dynamic> map) {
    return Intercept(
      timestamp: DateTime.now(),
      appName: map['app'] ?? 'Unknown',
      reason: map['reason'] ?? 'Safety Protocol',
      imagePath: map['image_path'],
      aiScore: (map['ai_score'] ?? 0.0).toDouble(),
    );
  }
}
