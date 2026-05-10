import 'package:flutter/material.dart';
import 'package:code_route_flutter/core/constants/app_colors.dart';
import 'package:code_route_flutter/data/models/theme_code.dart';
import 'package:code_route_flutter/screens/tests/test_screen.dart';
import 'package:code_route_flutter/services/user_progress_service.dart';

class ThemeSelectionScreen extends StatefulWidget {
  const ThemeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<ThemeSelectionScreen> createState() => _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends State<ThemeSelectionScreen> {
  final _progressService = UserProgressService();
  List<ThemeCode> _themes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadThemesData();
  }

  Future<void> _loadThemesData() async {
    final permit = await _progressService.getSelectedPermitCode();
    final allThemes = ThemeCode.getAllThemes();
    
    List<ThemeCode> updatedThemes = [];
    for (var t in allThemes) {
      final progress = await _progressService.getThemeProgress(
        themeId: t.id,
        permitCode: permit,
      );
      // Simulation du nombre de questions répondues basé sur le progrès pour l'affichage
      int answered = (progress * t.questionsTotal).toInt();
      
      updatedThemes.add(ThemeCode(
        id: t.id,
        name: t.name,
        icon: t.icon,
        progress: progress,
        questionsTotal: t.questionsTotal,
        questionsAnswered: answered,
      ));
    }

    if (mounted) {
      setState(() {
        _themes = updatedThemes;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.backgroundDark, const Color(0xFF1E1B4B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                title: const Text('Révision par thème'),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              Expanded(
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
                  : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _themes.length,
                  itemBuilder: (context, index) {
                    final t = _themes[index];
                    final color = t.progress > 0.8
                        ? AppColors.success
                        : t.progress > 0.5
                            ? AppColors.warning
                            : (t.progress > 0 ? AppColors.secondaryPink : Colors.grey);
                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 300 + (index * 40)),
                      tween: Tween(begin: 0.0, end: 1.0),
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: Opacity(opacity: value, child: child),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.cardBackground.withOpacity(0.7),
                              AppColors.cardBackground.withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: color.withOpacity(0.3),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TestScreen(
                                    questionCount: 20,
                                    timePerQuestion: 20,
                                    requiredScore: 16,
                                    challengeTitle: 'Révision: ${t.name}',
                                    themeIdFilter: t.id,
                                  ),
                                ),
                              );
                              _loadThemesData(); // Recharger au retour
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              color.withOpacity(0.3),
                                              color.withOpacity(0.1),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Center(
                                          child: Text(t.icon, style: const TextStyle(fontSize: 24)),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          t.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '${(t.progress * 100).toInt()}%',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: color,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                        FractionallySizedBox(
                                          widthFactor: t.progress.clamp(0.01, 1.0), // Un minimum pour voir la couleur
                                          child: Container(
                                            height: 8,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [color, color.withOpacity(0.7)],
                                              ),
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: [
                                                if (t.progress > 0)
                                                BoxShadow(
                                                  color: color.withOpacity(0.5),
                                                  blurRadius: 8,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        size: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${t.questionsAnswered}/${t.questionsTotal} questions répondues',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
