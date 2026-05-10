import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:code_route_flutter/screens/dashcam/dashcam_live_scan_screen.dart';

class DashcamScanScreen extends StatelessWidget {
  const DashcamScanScreen({Key? key}) : super(key: key);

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
                  center: const Alignment(0, -0.2),
                  radius: 1.2,
                  colors: [
                    const Color(0xFF0891B2).withOpacity(0.1),
                    const Color(0xFF020617),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      _HeroScannerCard(
                        icon: Icons.center_focus_strong_rounded,
                        color: const Color(0xFF38BDF8),
                        title: 'DASHCAM SCAN AI',
                        subtitle: 'Utilisez la puissance de l\'IA pour identifier les panneaux et situations réelles en direct.',
                      ),
                      const SizedBox(height: 24),
                      _FeatureBox(
                        icon: Icons.remove_red_eye_outlined,
                        title: 'RECONNAISSANCE IN-SITU',
                        desc: 'Liez la théorie à la pratique en observant votre environnement.',
                      ),
                      const SizedBox(height: 16),
                      _FeatureBox(
                        icon: Icons.auto_awesome_rounded,
                        title: 'ANALYSE INTELLIGENTE',
                        desc: 'Détection automatique des panneaux de signalisation.',
                      ),
                      const SizedBox(height: 16),
                      _FeatureBox(
                        icon: Icons.menu_book_rounded,
                        title: 'LEÇONS CONTEXTUELLES',
                        desc: 'Apprenez directement depuis le contexte de la route.',
                      ),
                      const SizedBox(height: 40),
                      _ScanButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const DashcamLiveScanScreen()),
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

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'DASHCAM SCAN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _HeroScannerCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _HeroScannerCard({required this.icon, required this.color, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: color.withOpacity(0.2), width: 1.5),
          ),
          child: Column(
            children: [
              _AnimatedScannerIcon(icon: icon, color: color),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedScannerIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  const _AnimatedScannerIcon({required this.icon, required this.color});

  @override
  State<_AnimatedScannerIcon> createState() => _AnimatedScannerIconState();
}

class _AnimatedScannerIconState extends State<_AnimatedScannerIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.1 + (_ctrl.value * 0.1)),
            shape: BoxShape.circle,
            border: Border.all(color: widget.color.withOpacity(0.3 + (_ctrl.value * 0.4))),
            boxShadow: [
              BoxShadow(color: widget.color.withOpacity(0.2 * _ctrl.value), blurRadius: 20 * _ctrl.value, spreadRadius: 5 * _ctrl.value),
            ],
          ),
          child: Icon(widget.icon, color: widget.color, size: 40),
        );
      },
    );
  }
}

class _FeatureBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatureBox({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0891B2), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                Text(desc, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _ScanButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0891B2).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0891B2),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_rounded, size: 24),
            SizedBox(width: 12),
            Text('SCANNER DANS LA RUE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}
