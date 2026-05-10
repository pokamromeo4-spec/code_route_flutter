import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:code_route_flutter/screens/home/main_navigation.dart';

class WelcomeCelebrationScreen extends StatefulWidget {
  const WelcomeCelebrationScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeCelebrationScreen> createState() => _WelcomeCelebrationScreenState();
}

class _WelcomeCelebrationScreenState extends State<WelcomeCelebrationScreen> {
  late ConfettiController _confettiController;
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    // Jouer l'effet et la voix
    Future.delayed(const Duration(milliseconds: 500), () async {
      _confettiController.play();
      _playWelcomeVoice();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
    });

    // Naviguer vers le menu principal après 5 secondes
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      }
    });
  }

  Future<void> _playWelcomeVoice() async {
    await _tts.setLanguage('fr-FR');
    await _tts.setSpeechRate(0.5);
    await _tts.speak("Bienvenue à bord mon ami ! Préparez-vous à l'aventure Elite Drive.");
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Cyber Background Glow
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: const Color(0xFF00E676).withOpacity(0.3), blurRadius: 100, spreadRadius: 50),
                ],
              ),
            ),
          ),
          
          // Confetti System
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 3.14 / 2, // vers le bas
              maxBlastForce: 5, 
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 50,
              gravity: 0.1,
              colors: const [Color(0xFF00E5FF), Color(0xFF00E676), Color(0xFFFF5252), Colors.amber],
            ),
          ),

          // Contenu Central
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar du Coach (Simulé)
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                  border: Border.all(color: const Color(0xFF00E676), width: 3),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/coach.png'), // Si l'image existe, sinon l'icône prend le relai
                    fit: BoxFit.cover,
                  ),
                ),
                child: const Icon(Icons.support_agent_rounded, size: 80, color: Color(0xFF00E676)),
              ),
              const SizedBox(height: 32),
              
              const Text(
                "BIENVENUE À BORD",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Votre entraînement commence maintenant.",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
