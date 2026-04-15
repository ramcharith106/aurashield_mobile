import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/void_lockdown_screen.dart';
import 'screens/knowledge_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// --- GLOBAL STATE MANAGEMENT ---
// This handles the gamification economy and UI themes without needing extra packages.
class AuraState extends ChangeNotifier {
  static const _methodChannel = MethodChannel('com.example.aurashield/methods');
  static const _eventChannel = EventChannel('com.example.aurashield/events');

  int credits = 0;
  int streakDays = 0;
  int threatsBlocked = 0;
  String currentEmotion = 'Happy';

  List<String> unlockedThemes = ['Happy'];
  List<Map<dynamic, dynamic>> interceptLogs = [];

  AuraState() {
    _initNativeListener();
  }

  static const _systemChannel = MethodChannel('com.example.aurashield/system');

  void _initNativeListener() {
    _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is Map && event['type'] == 'intercept') {
        interceptLogs.insert(0, event);
        threatsBlocked++;
        credits += 5; // gamification reward
        notifyListeners();

        // Physically trap the user in the Void Lockdown when an intercept (explicit content) occurs
        _pushVoidScreen();
      }
    });

    _systemChannel.setMethodCallHandler((call) async {
       if (call.method == 'show_block_screen') {
         _pushVoidScreen();
       }
    });
  }

  bool _isVoidActive = false;

  void _pushVoidScreen() {
    if (navigatorKey.currentState != null && !_isVoidActive) {
      _isVoidActive = true;
      // Engage Native Lockout
      _methodChannel.invokeMethod('setPenaltyState', {'active': true});
      
      navigatorKey.currentState!.push(
        MaterialPageRoute(builder: (_) => const VoidLockdownScreen())
      ).then((_) {
        _isVoidActive = false;
        // After Void, force them into Knowledge if not already cleared
        navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (_) => const KnowledgeScreen(isForced: true))
        );
      });
    }
  }

  void setPenaltyState(bool active) {
    _methodChannel.invokeMethod('setPenaltyState', {'active': active});
  }

  // Theme Data Dictionary
  final Map<String, Map<String, dynamic>> themes = {
    'Happy': {
      'primary': const Color(0xFF26A69A), // Mint
      'secondary': const Color(0xFF1A237E), // Indigo
      'cost': 0,
      'reqStreak': 0,
    },
    'Angry': {
      'primary': const Color(0xFFFF5252), // Neon Red
      'secondary': const Color(0xFF8B0000), // Dark Blood
      'cost': 100,
      'reqStreak': 3,
    },
    'Sad': {
      'primary': const Color(0xFF81D4FA), // Tear Blue
      'secondary': const Color(0xFF263238), // Gloom Grey
      'cost': 150,
      'reqStreak': 5,
    },
    'Proud': {
      'primary': const Color(0xFFFFD700), // Gold
      'secondary': const Color(0xFFB87333), // Bronze
      'cost': 300,
      'reqStreak': 14,
    },
    'Sigma': {
      'primary': const Color(0xFF00E5FF), // Cyber Cyan
      'secondary': const Color(0xFF000000), // Void Black
      'cost': 1000,
      'reqStreak': 30,
    },
  };

  Color get primaryColor => themes[currentEmotion]!['primary'];
  Color get secondaryColor => themes[currentEmotion]!['secondary'];

  void buyAndEquipTheme(String emotion) {
    int cost = themes[emotion]!['cost'];
    int req = themes[emotion]!['reqStreak'];

    if (unlockedThemes.contains(emotion)) {
      currentEmotion = emotion;
      notifyListeners();
    } else if (credits >= cost && streakDays >= req) {
      credits -= cost;
      unlockedThemes.add(emotion);
      currentEmotion = emotion;
      notifyListeners();
    }
  }

  // Mock function to test gamification and Void Lockdown visually
  void simulateBlock() {
    threatsBlocked += 1;
    credits += 5; 
    
    final mockEvent = {
        'type': 'intercept',
        'app': 'Simulated Threat',
        'reason': 'Manual Penetration Test',
        'ai_score': 0.99
    };
    interceptLogs.insert(0, mockEvent);
    notifyListeners();

    _pushVoidScreen();
  }
}

// Global instance for single-file architecture
final auraState = AuraState();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Color(0xFF0A0A0A),
    ),
  );
  runApp(const AuraShieldApp());
}

class AuraShieldApp extends StatelessWidget {
  const AuraShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auraState,
      builder: (context, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'AuraShield',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0A0A0A), // AMOLED Black
            colorScheme: ColorScheme.dark(
              primary: auraState.primaryColor,
              secondary: auraState.secondaryColor,
              surface: const Color(0xFF121212),
            ),
            textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
          ),
          home: const MainShell(),
        );
      },
    );
  }
}

// --- NAVIGATION SHELL ---
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CalmCommandDashboard(),
    const ThemeShopScreen(), // Replaced Engine Room with the Gamification Shop
    const ThreatLedgerScreen(),
    const AccountabilityScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: auraState,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              backgroundColor: const Color(0xFF0A0A0A),
              selectedItemColor: auraState.primaryColor,
              unselectedItemColor: Colors.white54,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.radar), label: 'Command'),
                BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Vault'),
                BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Ledger'),
                BottomNavigationBarItem(icon: Icon(Icons.shield), label: 'Ally'),
              ],
            ),
          );
        }
      ),
    );
  }
}

// --- SCREEN 1: CALM COMMAND DASHBOARD ---
class CalmCommandDashboard extends StatefulWidget {
  const CalmCommandDashboard({super.key});

  @override
  State<CalmCommandDashboard> createState() => _CalmCommandDashboardState();
}

class _CalmCommandDashboardState extends State<CalmCommandDashboard> with SingleTickerProviderStateMixin {
  late AnimationController _nebulaController;
  bool _isBreathing = false;
  
  static const MethodChannel _methodChannel = MethodChannel('com.example.aurashield/methods');

  @override
  void initState() {
    super.initState();
    _nebulaController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _nebulaController.dispose();
    super.dispose();
  }

  Future<void> _triggerSigmaLockdown() async {
    HapticFeedback.heavyImpact();
    try {
      await _methodChannel.invokeMethod('startAbsoluteBlock');
    } catch (e) {
      debugPrint("Native bridge error: $e");
    }
  }

  void _triggerGroundingExercise() {
    setState(() => _isBreathing = true);
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _isBreathing = false);
      HapticFeedback.vibrate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Emotion Nebula
          AnimatedBuilder(
            animation: Listenable.merge([_nebulaController, auraState]),
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.5 + (_nebulaController.value * 0.2)),
                    radius: 1.5,
                    colors: [auraState.secondaryColor, const Color(0xFF0A0A0A)],
                  ),
                ),
              );
            },
          ),
          
          // Wrapped in SingleChildScrollView to prevent UI overflow on smaller screens
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // The Robot Avatar
                  const EmotionRobotAvatar().animate().fade().scale(),
                  const SizedBox(height: 30),
                  
                  // Scorecard
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Integrity Scorecard", style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: auraState,
                          builder: (context, child) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("${auraState.streakDays} Days", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: auraState.primaryColor)),
                                Icon(Icons.shield_rounded, color: auraState.primaryColor, size: 32),
                              ],
                            );
                          }
                        ),
                        const SizedBox(height: 4),
                        AnimatedBuilder(
                          animation: auraState,
                          builder: (context, child) => Text("Threats Neutralized: ${auraState.threatsBlocked}", style: const TextStyle(fontSize: 12, color: Colors.white54)),
                        ),
                      ],
                    ),
                  ).animate().fade(delay: 200.ms).slideX(begin: 0.1),
                  
                  const SizedBox(height: 20),
                  
                  // The Credit Economy Display
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Aura Vault", style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AnimatedBuilder(
                              animation: auraState,
                              builder: (context, child) {
                                return _LedgerStat(label: "Available Credits", value: "${auraState.credits} ¢", icon: Icons.stars);
                              }
                            ),
                            // Test Button to simulate the backend blocking something and generating credits
                            TextButton.icon(
                              onPressed: () => auraState.simulateBlock(),
                              icon: const Icon(Icons.add_task),
                              label: const Text("Sim Block"),
                              style: TextButton.styleFrom(foregroundColor: Colors.white54),
                            )
                          ],
                        ),
                      ],
                    ),
                  ).animate().fade(delay: 400.ms).slideX(begin: 0.1),
                  
                  const SizedBox(height: 40),
                  
                  // Sigma Lockdown Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withOpacity(0.1),
                        foregroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                      ),
                      onPressed: _triggerSigmaLockdown,
                      child: Text("SIGMA LOCKDOWN", style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    ),
                  ).animate().fade(delay: 600.ms).slideY(begin: 0.5),
                  const SizedBox(height: 80), // Padding for FAB
                ],
              ),
            ),
          ),

          if (_isBreathing)
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: auraState,
                      builder: (context, child) {
                        return Container(
                          width: 150, height: 150,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: auraState.primaryColor.withOpacity(0.3), border: Border.all(color: auraState.primaryColor, width: 2)),
                        ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(0.8, 0.8), end: const Offset(1.5, 1.5), duration: 4.seconds);
                      }
                    ),
                    const SizedBox(height: 40),
                    AnimatedBuilder(
                      animation: auraState,
                      builder: (context, child) => Text("Breathe In...", style: GoogleFonts.lexend(fontSize: 24, color: auraState.primaryColor)).animate(onPlay: (c) => c.repeat(reverse: true)).fade(duration: 4.seconds),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: auraState,
        builder: (context, child) {
          return GestureDetector(
            onLongPress: _triggerGroundingExercise,
            child: FloatingActionButton.extended(
              backgroundColor: auraState.primaryColor,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hold to start Grounding Exercise"))),
              icon: const Icon(Icons.air, color: Colors.black),
              label: Text("Ground", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.black)),
            ),
          );
        }
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// --- ROBOT EMOTION AVATAR ---
class EmotionRobotAvatar extends StatelessWidget {
  const EmotionRobotAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auraState,
      builder: (context, child) {
        String emotion = auraState.currentEmotion;
        Color glow = auraState.primaryColor;
        
        // Define Robot Eyes based on emotion
        String leftEye = "^"; String rightEye = "^";
        if (emotion == 'Angry') { leftEye = "\\"; rightEye = "/"; }
        if (emotion == 'Sad') { leftEye = "u"; rightEye = "u"; }
        if (emotion == 'Proud') { leftEye = "⌐■"; rightEye = "■"; }
        if (emotion == 'Sigma') { leftEye = "━"; rightEye = "━"; }

        return Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: glow.withOpacity(0.5), width: 2),
            boxShadow: [
              BoxShadow(color: glow.withOpacity(0.2), blurRadius: 20, spreadRadius: 5)
            ]
          ),
          child: Center(
            child: Text(
              "$leftEye  _  $rightEye", 
              style: TextStyle(color: glow, fontSize: 24, fontWeight: FontWeight.bold)
            ),
          ),
        ).animate(key: ValueKey(emotion)).shake(duration: 300.ms, hz: emotion == 'Angry' ? 4 : 1);
      }
    );
  }
}

// --- SCREEN 2: THE GAMIFICATION VAULT (THEME SHOP) ---
class ThemeShopScreen extends StatelessWidget {
  const ThemeShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Aura Vault", style: GoogleFonts.lexend()),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimatedBuilder(
        animation: auraState,
        builder: (context, child) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: auraState.themes.length,
            itemBuilder: (context, index) {
              String themeName = auraState.themes.keys.elementAt(index);
              var data = auraState.themes[themeName]!;
              bool isUnlocked = auraState.unlockedThemes.contains(themeName);
              bool isActive = auraState.currentEmotion == themeName;
              bool canAfford = auraState.credits >= data['cost'] && auraState.streakDays >= data['reqStreak'];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 20, height: 20,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: data['primary']),
                              ),
                              const SizedBox(width: 12),
                              Text(themeName, style: GoogleFonts.lexend(fontSize: 18, color: Colors.white, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
                            ],
                          ),
                          if (isActive)
                            const Text("EQUIPPED", style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold))
                          else if (isUnlocked)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.white12),
                              onPressed: () => auraState.buyAndEquipTheme(themeName),
                              child: const Text("EQUIP", style: TextStyle(color: Colors.white)),
                            )
                          else
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: canAfford ? data['primary'] : Colors.white12),
                              onPressed: canAfford ? () => auraState.buyAndEquipTheme(themeName) : null,
                              child: Text("${data['cost']} ¢", style: TextStyle(color: canAfford ? Colors.black : Colors.white54)),
                            )
                        ],
                      ),
                      if (!isUnlocked) ...[
                        const SizedBox(height: 8),
                        Text("Requires: ${data['reqStreak']} Day Streak", style: TextStyle(color: auraState.streakDays >= data['reqStreak'] ? Colors.green : Colors.redAccent, fontSize: 12)),
                      ]
                    ],
                  ),
                ),
              ).animate().fade(delay: Duration(milliseconds: 100 * index)).slideX();
            },
          );
        }
      ),
    );
  }
}

// --- SCREEN 3: THREAT LEDGER ---
class ThreatLedgerScreen extends StatelessWidget {
  const ThreatLedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Intercept Log", style: GoogleFonts.lexend()), backgroundColor: Colors.transparent, elevation: 0),
      body: AnimatedBuilder(
        animation: auraState,
        builder: (context, child) {
          if (auraState.interceptLogs.isEmpty) {
            return const Center(child: Text("No threats intercepted yet.", style: TextStyle(color: Colors.white54)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: auraState.interceptLogs.length,
            itemBuilder: (context, index) {
              final log = auraState.interceptLogs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: GlassCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.block, color: Colors.redAccent),
                    title: Text(log['app'] ?? "Unknown App", style: GoogleFonts.lexend(color: Colors.white)),
                    subtitle: Text("${log['reason'] ?? 'AI Match'} - Conf: ${((log['ai_score'] ?? 0.0) * 100).toInt()}%\nJust now", style: const TextStyle(color: Colors.white54)),
                    isThreeLine: true,
                  ),
                ),
              ).animate().fade().slideX();
            },
          );
        }
      ),
    );
  }
}

// --- SCREEN 4: ACCOUNTABILITY MATRIX ---
class AccountabilityScreen extends StatefulWidget {
  const AccountabilityScreen({super.key});

  @override
  State<AccountabilityScreen> createState() => _AccountabilityScreenState();
}

class _AccountabilityScreenState extends State<AccountabilityScreen> {
  static const _methodChannel = MethodChannel('com.example.aurashield/methods');
  static const _smsChannel = EventChannel('com.example.aurashield/sms');
  final TextEditingController _contactController = TextEditingController();
  bool _tamperLock = false;
  String _generatedOtp = "";
  bool _isAwaitingOtp = false;

  void _sendOtp(BuildContext context) async {
    final phone = _contactController.text.trim();
    if (phone.isEmpty) return;
    
    // Generate dummy OTP
    _generatedOtp = (100000 + Random().nextInt(900000)).toString();
    setState(() => _isAwaitingOtp = true);

    var status = await Permission.sms.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("SMS permission is required to enforce Anti-Cheat protocol.")));
      return;
    }

    try {
      await _methodChannel.invokeMethod('sendSms', {
        'phone': phone,
        'message': '[AuraShield] Your accountability OTP is: $_generatedOtp'
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("OTP Sent to $phone.")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Warning: Could not send SMS physically. Proceeding in dry-run.")));
    }

    // Set up SMS Listener to detect if user receives it locally using EventChannel
    _smsChannel.receiveBroadcastStream().listen((message) {
      if (message is String && message.contains(_generatedOtp)) {
        // Fraud detected! SMS arrived on local device.
        _punishFraud(context);
      }
    });
  }

  void _punishFraud(BuildContext context) {
    setState(() => _isAwaitingOtp = false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.redAccent.withOpacity(0.1),
        title: Text("FRAUD DETECTED", style: GoogleFonts.lexend(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: const Text("Not the right number, give me another. You cannot use your own device to bypass security.", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () {
              _contactController.clear();
              Navigator.pop(context);
            },
            child: const Text("I UNDERSTAND", style: TextStyle(color: Colors.redAccent)),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ally Network", style: GoogleFonts.lexend()), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedBuilder(
                    animation: auraState,
                    builder: (context, child) => Text("Accountability Partner", style: GoogleFonts.lexend(color: auraState.primaryColor))
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _contactController,
                    decoration: InputDecoration(
                      hintText: "partner@email.com or +123...",
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.black26,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      prefixIcon: const Icon(Icons.contacts, color: Colors.white54),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isAwaitingOtp)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: auraState.primaryColor),
                        onPressed: () => _sendOtp(context),
                        child: const Text("Send Verification OTP", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  if (_isAwaitingOtp)
                    Column(
                      children: [
                        TextField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: "Enter OTP received by partner",
                            filled: true,
                            fillColor: Colors.black26,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          onSubmitted: (val) {
                            if (val == _generatedOtp) {
                              setState(() => _isAwaitingOtp = false);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Partner secured.")));
                            }
                          },
                        ),
                        TextButton(
                          onPressed: () { 
                            // Simulate local reception for testing purposes if pressed directly by debug 
                            // Or purely just cancel. We'll use this to manually trigger the cheat if they want.
                            _punishFraud(context);
                          },
                          child: const Text("Simulate Cheat (Receive SMS Locally)", style: TextStyle(color: Colors.orangeAccent, fontSize: 10)),
                        )
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GlassCard(
              child: SwitchListTile(
                title: Text("Tamper Lock", style: GoogleFonts.lexend()),
                subtitle: const Text("Requires Partner PIN to disable shield.", style: TextStyle(fontSize: 12, color: Colors.white54)),
                value: _tamperLock,
                activeColor: Colors.redAccent,
                onChanged: (val) => setState(() => _tamperLock = val),
              ),
            ),
          ],
        ).animate().fade(),
      ),
    );
  }
}

// --- SHARED COMPONENTS ---
class GlassCard extends StatelessWidget {
  final Widget child;
  const GlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _LedgerStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _LedgerStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auraState,
      builder: (context, child) {
        return Column(
          children: [
            Icon(icon, color: auraState.primaryColor, size: 28),
            const SizedBox(height: 8),
            Text(value, style: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
          ],
        );
      }
    );
  }
}