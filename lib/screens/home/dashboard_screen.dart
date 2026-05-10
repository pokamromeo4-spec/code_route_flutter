import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:code_route_flutter/screens/profile/profile_screen.dart';
import 'package:code_route_flutter/screens/series/series_screen.dart';
import 'package:code_route_flutter/screens/cours/cours_list_screen.dart';
import 'package:code_route_flutter/screens/guides/guides_screen.dart';
import 'package:code_route_flutter/screens/candidat/candidat_screen.dart';
import 'package:code_route_flutter/screens/arena/code_arena_screen.dart';
import 'package:code_route_flutter/screens/dashcam/dashcam_scan_screen.dart';
import 'package:code_route_flutter/data/models/permis_category.dart';
import 'package:code_route_flutter/screens/categories/category_selection_screen.dart';
import 'package:code_route_flutter/screens/themes/theme_selection_screen.dart';
import 'package:code_route_flutter/services/user_progress_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  final _progressService = UserProgressService();
  String? _selectedCategory;
  IconData _categoryIcon = Icons.directions_car;
  String _userName = 'Utilisateur';
  
  // Statistiques dynamiques
  int _successRate = 0;
  int _testsCount = 0;
  int _mistakesCount = 0;
  int _streakCount = 0;
  int _xp = 0;
  int _level = 1;
  double _circulationProgress = 0.0;
  double _conductorProgress = 0.0;
  double _roadProgress = 0.0;

  late AnimationController _gaugeController;
  late AnimationController _appearController;

  @override
  void initState() {
    super.initState();
    _loadUserData();

    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();

    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    _appearController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final selectedPermit = await _progressService.getSelectedPermitCode();
    final permitStats = await _progressService.getStatsForPermit(selectedPermit);
    setState(() {
      _selectedCategory = selectedPermit;
      _userName = prefs.getString('candidat_prenom') ?? prefs.getString('userName') ?? 'Roméo';
      
      _successRate = permitStats.successRate;
      _testsCount = permitStats.testsCount;
      _mistakesCount = permitStats.mistakesCount;
      _streakCount = permitStats.streakCount;
      _xp = permitStats.xp;
      _level = permitStats.level;
      
      _circulationProgress = prefs.getDouble('prog_${selectedPermit.toUpperCase()}_1') ??
          prefs.getDouble('prog_circulation') ??
          0.0;
      _conductorProgress = prefs.getDouble('prog_${selectedPermit.toUpperCase()}_2') ??
          prefs.getDouble('prog_conductor') ??
          0.0;
      _roadProgress = prefs.getDouble('prog_${selectedPermit.toUpperCase()}_3') ??
          prefs.getDouble('prog_road') ??
          0.0;

      if (_selectedCategory != null) {
        try {
          final category = PermisCategory.getAllCategories().firstWhere(
            (c) => c.code == _selectedCategory,
            orElse: () => PermisCategory.getAllCategories().first,
          );
          _categoryIcon = category.icon;
        } catch (_) {}
      }
    });
  }

  Future<void> _showCategorySelection() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const CategorySelectionScreen()),
    );
    if (result != null) {
      final categories = PermisCategory.getAllCategories();
      final category = categories.firstWhere((c) => c.code == result);
      setState(() {
        _selectedCategory = result;
        _categoryIcon = category.icon;
      });
      await _progressService.setSelectedPermitCode(result);
      await _loadUserData();
    }
  }

  Widget _buildAnimatedElement({required Widget child, required double index}) {
    return AnimatedBuilder(
      animation: _appearController,
      builder: (context, childWidget) {
        final double delay = index * 0.1;
        final double start = delay;
        final double end = (delay + 0.4).clamp(0.0, 1.0);
        final double t = ((_appearController.value - start) / (end - start)).clamp(0.0, 1.0);
        final curve = Curves.easeOutCubic.transform(t);

        return Opacity(
          opacity: curve,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B101E), // Très sombre, presque noir/bleu marine
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom Top App Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
                        image: const DecorationImage(
                          image: AssetImage('assets/images/candidat_bg.jpg'), // Fallback
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: const Icon(Icons.person, color: Colors.white24),
                    ),
                    const SizedBox(width: 12),
                    // Titles
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PILOT STATUS',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                        ),
                        Text(
                          'ELITE DRIVE',
                          style: TextStyle(
                            color: Color(0xFF00E5FF), 
                            fontSize: 18, 
                            fontWeight: FontWeight.w900, 
                            fontStyle: FontStyle.italic,
                            letterSpacing: 1.2
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Actions: Category and Profile
                    GestureDetector(
                      onTap: _showCategorySelection,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(_categoryIcon, color: const Color(0xFF00E5FF), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              _selectedCategory ?? 'Catégorie',
                              style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ProfileScreen()),
                        );
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF00E5FF).withOpacity(0.1),
                          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                        ),
                        child: const Icon(Icons.person_outline, color: Color(0xFF00E5FF), size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    _buildAnimatedElement(
                      index: 0,
                      child: Row(
                        children: [
                          const Text(
                            'Bonjour, ',
                            style: TextStyle(color: Color(0xFF00E5FF), fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _userName,
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    _buildAnimatedElement(
                      index: 0.5,
                      child: const Text(
                        'SYSTEM READY • OPTIMAL CALIBRATION',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5),
                      ),
                    ),
                    const SizedBox(height: 35),

                    // Gauges
                    _buildAnimatedElement(
                      index: 1,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildGlowingGauge(_successRate.toDouble(), 100, '$_successRate%', 'RÉUSSITE', const Color(0xFF00E5FF)),
                          _buildGlowingGauge(_testsCount.toDouble(), 100, '$_testsCount', 'TESTS', const Color(0xFF00E5FF)),
                          _buildGlowingGauge(_mistakesCount.toDouble(), 100, '$_mistakesCount', 'FAUTES', const Color(0xFFFF79C6)),
                          _buildGlowingGauge(_streakCount.toDouble(), 30, '${_streakCount}j', 'SÉRIE', const Color(0xFF50FA7B)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),

                    // Level Card
                    _buildAnimatedElement(
                      index: 2,
                      child: _buildLevelCard(),
                    ),
                    const SizedBox(height: 30),

                    // Overview Section
                    _buildAnimatedElement(
                      index: 3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(width: 3, height: 16, color: const Color(0xFF00E5FF)),
                              const SizedBox(width: 8),
                              const Text(
                                'APERÇU',
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, letterSpacing: 1),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'TELEMETRY FEED',
                                style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const ThemeSelectionScreen()),
                                  );
                                },
                                child: const Text(
                                  'Voir tout',
                                  style: TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Overview Card
                    _buildAnimatedElement(
                      index: 4,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131C2D),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.05)),
                        ),
                        child: Column(
                          children: [
                            _buildProgressRow(Icons.alt_route, 'Circulation', _circulationProgress, const Color(0xFF00E5FF)),
                            const SizedBox(height: 25),
                            _buildProgressRow(Icons.psychology, 'Le conducteur', _conductorProgress, const Color(0xFF00E5FF)),
                            const SizedBox(height: 25),
                            _buildProgressRow(Icons.straight, 'La route', _roadProgress, const Color(0xFF64748B)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Quick Actions
                    _buildAnimatedElement(
                      index: 5,
                      child: _buildQuickActions(),
                    ),
                    const SizedBox(height: 40), // Bottom padding
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlowingGauge(double value, double max, String text, String label, Color color) {
    final percentage = value / max;

    return Column(
      children: [
        SizedBox(
          width: 65,
          height: 65,
          child: AnimatedBuilder(
            animation: _gaugeController,
            builder: (context, child) {
              return CustomPaint(
                painter: GlowingGaugePainter(
                  value: _gaugeController.value * percentage,
                  color: color,
                ),
                child: Center(
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1),
        ),
      ],
    );
  }

  Widget _buildLevelCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.02), blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NIVEAU $_level',
                    style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _level < 5 ? 'Conducteur Débutant' : 'Pilote Confirmé',
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.emoji_events, color: Color(0xFF00E5FF), size: 22),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PROGRESSION EXP',
                style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              Text(
                '$_xp / ${_level * 1000} XP',
                style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_xp % 1000) / 1000,
              backgroundColor: const Color(0xFF1E293B),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(IconData icon, String title, double progress, Color color) {
    bool isZero = progress == 0.0;
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white54, size: 18),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(color: isZero ? const Color(0xFF64748B) : color, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFF1E293B),
            valueColor: AlwaysStoppedAnimation<Color>(isZero ? Colors.transparent : color),
            minHeight: 4,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runAlignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 16,
        children: [
          _buildActionItem(
              Icons.traffic,
              'Séries',
              const Color(0xFF00E5FF),
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SeriesScreen()))),
          _buildActionItem(
              Icons.explore,
              'Guides',
              const Color(0xFF50FA7B),
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => GuidesScreen()))),
          _buildActionItem(
              Icons.assignment_ind_outlined,
              'Candidat',
              const Color(0xFFFF79C6),
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CandidatScreen()))),
          _buildActionItem(
              Icons.play_circle_outline,
              'Cours',
              const Color(0xFFBD93F9),
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CoursListScreen()))),
          _buildActionItem(
              Icons.emoji_events_outlined,
              'Code Arena',
              const Color(0xFFF1FA8C),
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CodeArenaScreen()))),
          _buildActionItem(
              Icons.center_focus_strong,
              'Dashcam',
              const Color(0xFFFF5555),
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DashcamScanScreen()))),
        ],
      ),
    );
  }

  Widget _buildActionItem(
      IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 70,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GlowingGaugePainter extends CustomPainter {
  final double value;
  final Color color;

  GlowingGaugePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background track
    final backgroundPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Draw full background circle
    canvas.drawArc(rect, 0, math.pi * 2, false, backgroundPaint);

    if (value > 0) {
      // Glow effect
      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, glowPaint);

      // Foreground gauge
      final gaugePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, gaugePaint);
    }
  }

  @override
  bool shouldRepaint(covariant GlowingGaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}
