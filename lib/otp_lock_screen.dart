import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'dart:async';

class OtpLockScreen extends StatefulWidget {
  final VoidCallback onSuccess;

  const OtpLockScreen({super.key, required this.onSuccess});

  @override
  State<OtpLockScreen> createState() => _OtpLockScreenState();
}

class _OtpLockScreenState extends State<OtpLockScreen> {
  String _partnerEmail = "";
  String _generatedOtp = "";
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  String _errorMsg = "";
  
  // Lone Wolf Properties
  bool _isLoneWolf = false;
  DateTime? _unlockTime;
  Timer? _timer;
  String _timeLeft = "";

  @override
  void initState() {
    super.initState();
    _loadState();
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    
    setState(() {
      _partnerEmail = prefs.getString('partner_email') ?? "";
      _isLoneWolf = _partnerEmail == "LONE_WOLF";
    });
    
    if (_isLoneWolf) {
      // Check if a vault already exists
      final vaultString = prefs.getString('lone_wolf_vault_time');
      if (vaultString != null) {
        _unlockTime = DateTime.parse(vaultString);
        _startVaultTimer();
      }
    } else {
      setState(() {
        _generatedOtp = (Random().nextInt(900000) + 100000).toString();
      });
      debugPrint("\n==================================");
      debugPrint("SECRET OTP DISPATCHED TO: $_partnerEmail");
      debugPrint("OTP CODE IS: $_generatedOtp");
      debugPrint("==================================\n");
    }
  }

  void _startVaultTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_unlockTime == null) return;
      
      final now = DateTime.now();
      if (now.isAfter(_unlockTime!)) {
        setState(() => _timeLeft = "UNLOCKED");
        _timer?.cancel();
        return;
      }
      
      final diff = _unlockTime!.difference(now);
      setState(() {
        _timeLeft = "${diff.inHours.toString().padLeft(2, '0')}:${(diff.inMinutes % 60).toString().padLeft(2, '0')}:${(diff.inSeconds % 60).toString().padLeft(2, '0')}";
      });
    });
  }

  Future<void> _initiateLoneWolfVault() async {
    final prefs = await SharedPreferences.getInstance();
    final targetTime = DateTime.now().add(const Duration(hours: 24));
    // Set for a full 24-hours to kill any dopamine urges!
    await prefs.setString('lone_wolf_vault_time', targetTime.toIso8601String());
    setState(() {
      _unlockTime = targetTime;
    });
    _startVaultTimer();
  }

  void _verifyOtp() {
    setState(() {
      _isLoading = true;
      _errorMsg = "";
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      if (_otpController.text.trim() == _generatedOtp) {
        Navigator.pop(context);
        widget.onSuccess();
      } else {
        setState(() {
          _errorMsg = "INVALID OTP. INTRUSION DENIED.";
          _isLoading = false;
          _otpController.clear();
        });
      }
    });
  }
  
  void _executeLoneWolfUnlock() async {
    if (_unlockTime != null && DateTime.now().isAfter(_unlockTime!)) {
        // Clear the vault so they can reset later
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('lone_wolf_vault_time');
        
        if (!mounted) return;
        Navigator.pop(context);
        widget.onSuccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: Text(_isLoneWolf ? '⏱️ TIME VAULT' : '🔒 MASTER LOCK'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_isLoneWolf ? Icons.hourglass_bottom : Icons.enhanced_encryption, size: 100, color: const Color(0xFFFF5555)),
              const SizedBox(height: 30),
              
              if (!_isLoneWolf) ...[
                const Text("VERIFICATION REQUIRED", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                const SizedBox(height: 15),
                Text("A 6-digit Master Key has been sent to:\n$_partnerEmail\n\nContact them to request access.", textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.white70, height: 1.5)),
                const SizedBox(height: 40),
                TextField(
                  controller: _otpController,
                  style: const TextStyle(fontSize: 30, letterSpacing: 10, color: Color(0xFF8BE9FD), fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    counterText: "",
                    hintText: "••••••",
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF6272A4), width: 2)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF8BE9FD), width: 3)),
                  ),
                ),
                if (_errorMsg.isNotEmpty)
                   Padding(padding: const EdgeInsets.only(top: 20), child: Text(_errorMsg, style: const TextStyle(color: Color(0xFFFF5555), fontWeight: FontWeight.bold, letterSpacing: 1))),
                const SizedBox(height: 40),
                _isLoading
                  ? const CircularProgressIndicator(color: Color(0xFF8BE9FD))
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8BE9FD), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                      onPressed: _verifyOtp,
                      child: const Text("VERIFY & UNLOCK", style: TextStyle(color: Color(0xFF282A36), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    ),
              ] else ...[
                 Text(_unlockTime == null ? "REQUEST DEACTIVATION" : "VAULT LOCKED", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                 const SizedBox(height: 15),
                 Text(_unlockTime == null 
                  ? "Are you sure? Once requested, the shield cannot be disabled until a massive 24-HOUR timeframe has expired."
                  : "The shield doors are bolted shut. Breathe. The urgency will pass before the timer expires.", 
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.white70, height: 1.5)),
                 const SizedBox(height: 40),
                 
                 if (_unlockTime != null)
                   Container(
                     padding: const EdgeInsets.all(20),
                     decoration: BoxDecoration(color: const Color(0xFF44475A), borderRadius: BorderRadius.circular(20)),
                     child: Text(_timeLeft, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFFF1FA8C), letterSpacing: 4)),
                   ),
                   
                 const SizedBox(height: 40),
                 
                 if (_unlockTime == null)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8BE9FD), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                      onPressed: _initiateLoneWolfVault,
                      child: const Text("START 24HR COUNTDOWN", style: TextStyle(color: Color(0xFF282A36), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    )
                 else if (_timeLeft == "UNLOCKED")
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF50FA7B), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                      onPressed: _executeLoneWolfUnlock,
                      child: const Text("PROCEED TO DEACTIVATE", style: TextStyle(color: Color(0xFF282A36), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    )
              ],
            ],
          ),
        ),
      ),
    );
  }
}
