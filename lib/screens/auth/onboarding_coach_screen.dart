import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:code_route_flutter/screens/auth/login_screen.dart';

class OnboardingCoachScreen extends StatefulWidget {
  const OnboardingCoachScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingCoachScreen> createState() => _OnboardingCoachScreenState();
}

class _OnboardingCoachScreenState extends State<OnboardingCoachScreen> with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  late AnimationController _animController;
  String _selectedPermit = 'B';

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Bienvenue futur conducteur !',
      'message': 'Je suis Max, votre coach personnel. Mon but est de vous accompagner jusqu\'à l\'obtention de votre code, sans stress !',
      'image': 'assets/images/coach_happy.png', // Placeholder ou utiliser une icône si l'image n'existe pas
      'icon': Icons.sentiment_very_satisfied_rounded,
      'isQuestion': false,
    },
    {
      'title': 'Quel permis visez-vous ?',
      'message': 'Chaque permis a ses spécificités. Sélectionnez celui que vous préparez pour que je puisse adapter les questions.',
      'icon': Icons.directions_car_rounded,
      'isQuestion': true,
      'options': ['A (Moto)', 'A1 (Moto légère)', 'B (Auto)', 'C (Poids lourd)'],
      'codes': ['A', 'A1', 'B', 'C'],
    },
    {
      'title': 'Prêt à relever le défi ?',
      'message': 'Nous allons utiliser des simulations Dashcam et des affrontements en Arena pour vous entraîner. C\'est parti !',
      'icon': Icons.rocket_launch_rounded,
      'isQuestion': false,
    }
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
      _animController.reset();
      _animController.forward();
    } else {
      // Fin de l'onboarding
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
      await prefs.setString('selected_permis_category', _selectedPermit);
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (c, a, b) => const LoginScreen(),
            transitionsBuilder: (c, a, b, child) => FadeTransition(opacity: a, child: child),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF0F172A),
                    const Color(0xFF1E1B4B),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Coach Icon/Avatar
                  AnimatedBuilder(
                    animation: _animController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: Curves.elasticOut.transform(_animController.value),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF3B5BDB).withOpacity(0.2),
                            border: Border.all(color: const Color(0xFF3B5BDB), width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF3B5BDB).withOpacity(0.3),
                                blurRadius: 30,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: Icon(
                            step['icon'] as IconData,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Message Bubble (Glassmorphism)
                  FadeTransition(
                    opacity: _animController,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            step['title'] as String,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            step['message'] as String,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.8),
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          
                          if (step['isQuestion'] == true) ...[
                            const SizedBox(height: 24),
                            ...(step['options'] as List<String>).asMap().entries.map((entry) {
                              int idx = entry.key;
                              String text = entry.value;
                              String code = (step['codes'] as List<String>)[idx];
                              bool isSelected = _selectedPermit == code;
                              
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedPermit = code;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                                    decoration: BoxDecoration(
                                      color: isSelected ? const Color(0xFF3B5BDB) : Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected ? const Color(0xFF5C7CFA) : Colors.white.withOpacity(0.1),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          text,
                                          style: TextStyle(
                                            color: isSelected ? Colors.white : Colors.white70,
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(Icons.check_circle, color: Colors.white, size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ]
                        ],
                      ),
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Next Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B5BDB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentStep == _steps.length - 1 ? 'Commencer' : 'Suivant',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Progress Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _steps.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentStep == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentStep == index ? const Color(0xFF3B5BDB) : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
