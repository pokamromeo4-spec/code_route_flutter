
import 'package:flutter/material.dart';
import 'package:code_route_flutter/data/permit_question_bank.dart';
import 'package:code_route_flutter/models/test_question.dart';
import 'package:code_route_flutter/screens/tests/test_screen.dart';
import 'package:code_route_flutter/services/user_progress_service.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({Key? key}) : super(key: key);

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> with SingleTickerProviderStateMixin {
  final _progressService = UserProgressService();
  String _selectedPermit = 'B';
  List<TestQuestion> _questions = const [];
  int _globalMastery = 0;
  bool _isLoading = true;
  late AnimationController _syncController;

  final Map<String, Map<String, dynamic>> _permitCategories = {
    'B': {'title': 'Voiture', 'icon': Icons.directions_car},
    'A': {'title': 'Moto', 'icon': Icons.two_wheeler},
    'C': {'title': 'Poids Lourd', 'icon': Icons.local_shipping},
    'D': {'title': 'Transport', 'icon': Icons.directions_bus},
  };

  @override
  void initState() {
    super.initState();
    _syncController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    _loadSeries();
  }
  @override
  void dispose() {
    _syncController.dispose();
    super.dispose();
  }

  Future<void> _loadSeries([String? permitCode]) async {
    setState(() => _isLoading = true);
    final permit = permitCode ?? await _progressService.getSelectedPermitCode();
    final questions = PermitQuestionBank.getQuestionsForPermit(permit);
    final stats = await _progressService.getStatsForPermit(permit);
    
    if (!mounted) return;
    setState(() {
      _selectedPermit = permit.toUpperCase();
      _questions = questions;
      _globalMastery = stats.successRate;
      _isLoading = false;
    });
    if (permitCode != null) {
      await _progressService.setSelectedPermitCode(permitCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1E),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF))),
      );
    }

    final totalQuestions = _questions.length;
    final totalSeries = PermitQuestionBank.getSeriesCountForPermit(_selectedPermit);
    final permitLabel = _permitCategories[_selectedPermit]?['title'] ?? 'Voiture';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      _buildTitleSection(),
                      const SizedBox(height: 20),
                      _buildDescriptionSection(permitLabel, totalQuestions, totalSeries),
                      const SizedBox(height: 30),
                      _buildGlobalMastery(),
                      const SizedBox(height: 30),
                      _buildCategoriesGrid(),
                      const SizedBox(height: 40),
                      _buildSeriesList(totalSeries, totalQuestions),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                  color: const Color(0xFF00E5FF).withOpacity(0.1),
                ),
                child: const Icon(Icons.settings_system_daydream, color: Color(0xFF00E5FF), size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'ELITE DRIVE // SYNC_OS',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const Icon(Icons.settings_input_antenna, color: Color(0xFF00E5FF), size: 22),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Positioned(
          left: 0,
          right: 0,
          child: Text(
            'PILOT CORE SELECTION',
            style: TextStyle(
              color: Colors.white.withOpacity(0.04),
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
            maxLines: 1,
            overflow: TextOverflow.visible,
          ),
        ),
        const Text(
          'SÉRIES',
          style: TextStyle(
            color: Color(0xFF00E5FF),
            fontSize: 56,
            fontWeight: FontWeight.w900,
            letterSpacing: -2.0,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(String permitLabel, int totalQuestions, int totalSeries) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: Color(0xFF00E5FF), width: 3),
        ),
      ),
      padding: const EdgeInsets.only(left: 15),
      child: Text(
        'Permis $_selectedPermit ($permitLabel) — Banque de $totalQuestions questions organisées en $totalSeries séries de ${PermitQuestionBank.questionsPerSeries} questions. Optimisez vos réflexes neuronaux pour le circuit réel.',
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 15,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildGlobalMastery() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Global Mastery',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_globalMastery%',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: _globalMastery / 100,
                  strokeWidth: 4,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  color: const Color(0xFF00E5FF),
                ),
                RotationTransition(
                  turns: _syncController,
                  child: const Icon(Icons.sync, color: Color(0xFF00E5FF), size: 28),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1.6,
      ),
      itemCount: _permitCategories.length,
      itemBuilder: (context, index) {
        String key = _permitCategories.keys.elementAt(index);
        var data = _permitCategories[key]!;
        bool isSelected = _selectedPermit == key;

        return GestureDetector(
          onTap: () {
            if (!isSelected) {
              _loadSeries(key);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF1E293B).withOpacity(0.5) : const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.8) : Colors.white.withOpacity(0.05),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: const Color(0xFF00E5FF).withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                )
              ] : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  data['icon'],
                  color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
                  size: 32,
                ),
                const SizedBox(height: 10),
                Text(
                  data['title'],
                  style: TextStyle(
                    color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSeriesList(int totalSeries, int totalQuestions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 1, color: const Color(0xFF00E5FF).withOpacity(0.3))),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'SÉRIES DISPONIBLES',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            Expanded(child: Container(height: 1, color: const Color(0xFF00E5FF).withOpacity(0.3))),
          ],
        ),
        const SizedBox(height: 20),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalSeries,
          itemBuilder: (context, index) {
            final int serieNumber = index + 1;
            final int startQuestion = (index * PermitQuestionBank.questionsPerSeries) + 1;
            final int endQuestion = (startQuestion + PermitQuestionBank.questionsPerSeries - 1).clamp(1, totalQuestions);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TestScreen(
                        questionCount: PermitQuestionBank.questionsPerSeries,
                        timePerQuestion: 20,
                        challengeTitle: 'SÉRIE ${serieNumber.toString().padLeft(2, '0')} • $_selectedPermit',
                        requiredScore: (PermitQuestionBank.questionsPerSeries * 0.7).ceil(),
                        seriesIndex: serieNumber,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Icon(Icons.play_arrow, color: Color(0xFF00E5FF), size: 24),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SÉRIE ${serieNumber.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Q. $startQuestion - $endQuestion // ${PermitQuestionBank.questionsPerSeries} DATA POINTS',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.2), size: 14),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}