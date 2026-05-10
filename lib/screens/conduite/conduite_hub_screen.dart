import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:code_route_flutter/screens/dashcam/dashcam_scan_screen.dart';
import 'package:code_route_flutter/screens/conduite/cockpit_screen.dart';
import 'package:code_route_flutter/screens/conduite/manoeuvres_screen.dart';

class ConduiteHubScreen extends StatelessWidget {
  const ConduiteHubScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          // Cyber Background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.4),
                  radius: 1.5,
                  colors: [
                    const Color(0xFF00E5FF).withOpacity(0.15),
                    const Color(0xFF020617),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      const Text(
                        "SIMULATEURS INTENSIFS",
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      _FeatureCard(
                        title: "COCKPIT INTERACTIF",
                        subtitle: "Apprenez à maîtriser le tableau de bord et les commandes (feux, clignotants...).",
                        icon: Icons.dashboard_customize_rounded,
                        color: const Color(0xFF00E5FF),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CockpitScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      _FeatureCard(
                        title: "DASHCAM SCAN",
                        subtitle: "Entraînez vos réflexes d'anticipation avec la caméra de votre téléphone.",
                        icon: Icons.center_focus_strong_rounded,
                        color: const Color(0xFF38BDF8),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const DashcamScanScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      _FeatureCard(
                        title: "MANŒUVRES PAS-À-PAS",
                        subtitle: "Apprenez l'ordre exact des actions pour faire un créneau ou vous insérer en toute sécurité.",
                        icon: Icons.route_rounded,
                        color: const Color(0xFF00E676),
                        isLocked: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ManoeuvresScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            "ZONE DE CONDUITE",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Préparez-vous à prendre le volant. Entraînez vos réflexes et vos automatismes avant l'auto-école.",
            style: TextStyle(
              color: Colors.white60,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isLocked;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isLocked ? Colors.white.withOpacity(0.02) : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isLocked ? Colors.white.withOpacity(0.05) : color.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: isLocked ? [] : [
                BoxShadow(
                  color: color.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isLocked ? Colors.white.withOpacity(0.05) : color.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: isLocked ? Colors.transparent : color.withOpacity(0.5)),
                  ),
                  child: Icon(
                    isLocked ? Icons.lock_outline_rounded : icon,
                    color: isLocked ? Colors.white30 : color,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isLocked ? Colors.white54 : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: isLocked ? Colors.white30 : Colors.white70,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLocked)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: color.withOpacity(0.5),
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
