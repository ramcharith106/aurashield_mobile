import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../models/intercept.dart';

enum EngineStatus { active, cooling, triggered }

class NativeBridgeService extends ChangeNotifier {
  static const _eventChannel = EventChannel('com.example.aurashield/events');
  static const _methodChannel = MethodChannel('com.example.aurashield/methods');
  static const _systemChannel = MethodChannel('com.example.aurashield/system');

  EngineStatus _status = EngineStatus.active;
  int _lastScanSpeed = 0;
  int _nodeCount = 0;
  double _aiConfidence = 0.0;
  List<Intercept> _intercepts = [];
  int _streak = 0;

  EngineStatus get status => _status;
  int get lastScanSpeed => _lastScanSpeed;
  int get nodeCount => _nodeCount;
  double get aiConfidence => _aiConfidence;
  List<Intercept> get intercepts => _intercepts;
  int get streak => _streak;

  NativeBridgeService() {
    _initListeners();
    _systemChannel.setMethodCallHandler(_handleSystemMethod);
  }

  void _initListeners() {
    _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is Map) {
        _handleNativeEvent(event);
      }
    });
  }

  Future<void> _handleSystemMethod(MethodCall call) async {
    if (call.method == 'show_block_screen') {
      _status = EngineStatus.triggered;
      notifyListeners();
    }
  }

  void _handleNativeEvent(Map<dynamic, dynamic> data) {
    // Expected format: { 'type': 'scan', 'speed': 78, 'nodes': 142 }
    // or { 'type': 'intercept', 'package': '...', 'reason': '...', 'confidence': 0.85 }
    
    final type = data['type'];
    if (type == 'scan') {
      _lastScanSpeed = data['speed'] ?? 0;
      _nodeCount = data['nodes'] ?? 0;
      _status = EngineStatus.active;
    } else if (type == 'intercept') {
      _status = EngineStatus.triggered;
      final intercept = Intercept.fromMap(data);
      _intercepts.insert(0, intercept);
      _aiConfidence = intercept.confidence;
      _streak = 0; // Reset streak on intercept
    }
    
    notifyListeners();
  }

  Future<void> startAbsoluteBlock() async {
    try {
      await _methodChannel.invokeMethod('startAbsoluteBlock');
    } on PlatformException catch (e) {
      debugPrint("Failed to start block: ${e.message}");
    }
  }

  Future<bool> isServiceRunning() async {
    try {
      return await _methodChannel.invokeMethod('isServiceRunning');
    } catch (_) {
      return false;
    }
  }

  Future<void> openAccessibilitySettings() async {
    try {
      await _methodChannel.invokeMethod('openSettings');
    } catch (_) {}
  }

  void resetStatus() {
    _status = EngineStatus.active;
    notifyListeners();
  }
  
  void incrementStreak() {
    _streak++;
    notifyListeners();
  }
}
