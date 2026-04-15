import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../models/intercept.dart';

class ShieldService extends ChangeNotifier {
  static const _eventChannel = EventChannel('com.example.aurashield/events');
  static const _methodChannel = MethodChannel('com.example.aurashield/methods');

  int _scanTime = 0;
  int _nodes = 0;
  double _aiScore = 0.0;
  List<Intercept> _intercepts = [];
  bool _isActive = true;

  int get scanTime => _scanTime;
  int get nodes => _nodes;
  double get aiScore => _aiScore;
  List<Intercept> get intercepts => _intercepts;
  bool get isActive => _isActive;

  ShieldService() {
    _initListeners();
  }

  void _initListeners() {
    _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is Map) {
        _handleNativeEvent(event);
      }
    });
  }

  void _handleNativeEvent(Map<dynamic, dynamic> data) {
    final type = data['type'];
    if (type == 'telemetry') {
      _scanTime = data['scan_time'] ?? 0;
      _nodes = data['nodes'] ?? 0;
      _aiScore = (data['ai_score'] ?? 0.0).toDouble();
    } else if (type == 'intercept') {
      _intercepts.insert(0, Intercept.fromMap(data));
    }
    notifyListeners();
  }

  void setShieldState(bool active) {
    _isActive = active;
    notifyListeners();
  }

  Future<void> startAbsoluteBlock() async {
    try {
      await _methodChannel.invokeMethod('startAbsoluteBlock');
    } catch (_) {}
  }
}
