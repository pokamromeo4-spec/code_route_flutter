import 'dart:async';

import 'package:code_route_flutter/core/constants/app_colors.dart';
import 'package:code_route_flutter/data/permit_question_bank.dart';
import 'package:code_route_flutter/data/test_questions.dart' as legacy_questions;
import 'package:code_route_flutter/models/test_question.dart';
import 'package:code_route_flutter/services/firebase/firestore_service.dart';
import 'package:code_route_flutter/services/user_progress_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:code_route_flutter/widgets/coach_dialog.dart';

class TestScreen extends StatefulWidget {
  final int questionCount;
  final int timePerQuestion;
  final int requiredScore;
  final bool failOnMistake;
  final String? challengeTitle;
  final bool isSignsOnly;
  final bool isPriorityOnly;
  final String? themeIdFilter;
  final int? seriesIndex;

  const TestScreen({
    Key? key,
    this.questionCount = 40,
    this.timePerQuestion = 10,
    this.requiredScore = 35,
    this.failOnMistake = false,
    this.challengeTitle,
    this.isSignsOnly = false,
    this.isPriorityOnly = false,
    this.themeIdFilter,
    this.seriesIndex,
  }) : super(key: key);

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final _firestoreService = FirestoreService();
  final _progressService = UserProgressService();

  late FlutterTts _flutterTts;
  List<TestQuestion> _questions = const [];
  String _selectedPermitCode = 'B';

  int _questionIndex = 0;
  int _score = 0;
  int _timeLeft = 10;
  bool _isLoadingQuestions = true;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initTts();
    _loadQuestions();
  }

  Future<void> _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setSpeechRate(0.5);
  }

  Future<void> _loadQuestions() async {
    final permit = await _progressService.getSelectedPermitCode();
    List<TestQuestion> allQuestions = [];

    try {
      if (widget.themeIdFilter != null) {
        allQuestions =
            await _firestoreService.getQuestionsByTheme(widget.themeIdFilter!);
      }
    } catch (_) {
      allQuestions = [];
    }

    if (allQuestions.isEmpty) {
      allQuestions = PermitQuestionBank.getQuestionsForPermit(permit);
    }

    if (allQuestions.isEmpty) {
      allQuestions = legacy_questions
          .getTestQuestions()
          .map((q) => q.copyWith(permitCode: permit))
          .toList();
    }

    if (widget.themeIdFilter != null) {
      allQuestions = allQuestions
          .where((q) => q.themeId == widget.themeIdFilter)
          .toList();
    }

    if (widget.isSignsOnly) {
      allQuestions =
          allQuestions.where((q) => q.tags.contains('signs')).toList();
    } else if (widget.isPriorityOnly) {
      allQuestions =
          allQuestions.where((q) => q.tags.contains('priority')).toList();
    }

    if (widget.seriesIndex != null) {
      final startIndex = (widget.seriesIndex! - 1) * widget.questionCount;
      if (startIndex < allQuestions.length) {
        _questions =
            allQuestions.skip(startIndex).take(widget.questionCount).toList();
      } else {
        _questions = allQuestions.reversed.take(widget.questionCount).toList();
      }
      _questions.shuffle();
    } else {
      allQuestions.shuffle();
      _questions = allQuestions.take(widget.questionCount).toList();
    }

    for (final q in _questions) {
      q.answers.shuffle();
    }

    if (!mounted) return;
    setState(() {
      _selectedPermitCode = permit.toUpperCase();
      _isLoadingQuestions = false;
    });
    
    await CoachDialog.show(
      context,
      tts: _flutterTts,
      type: CoachDialogType.intro,
    );
    
    if (!mounted) return;
    _startTimer();
    _speakQuestion();
  }

  void _startTimer() {
    _timeLeft = widget.timePerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _timeLeft--;
      });

      if (_timeLeft <= 0) {
        _nextQuestion();
      }
    });
  }

  Future<void> _speakQuestion() async {
    await _flutterTts.stop();
    if (_questions.isEmpty || _questionIndex >= _questions.length) return;
    await _flutterTts.speak(_questions[_questionIndex].question);
  }

  Future<void> _answerQuestion(bool correct, {String? selectedAnswerText}) async {
    _timer?.cancel();

    if (correct) {
      _score++;
      await CoachDialog.show(context, tts: _flutterTts, type: CoachDialogType.success);
      if (!mounted) return;
      _showExplanationDialog();
      return;
    }

    if (widget.failOnMistake) {
      await CoachDialog.show(context, tts: _flutterTts, type: CoachDialogType.failure);
      if (!mounted) return;
      _showWrongAnswerDialog(selectedAnswerText: selectedAnswerText, onContinue: () {
        _showResult(immediateFail: true);
      });
      return;
    }

    await CoachDialog.show(context, tts: _flutterTts, type: CoachDialogType.failure);
    if (!mounted) return;
    _showWrongAnswerDialog(selectedAnswerText: selectedAnswerText, onContinue: _nextQuestion);
  }

  void _showExplanationDialog() {
    final question = _questions[_questionIndex];
    final correctAnswer = question.answers.firstWhere(
      (a) => a.isCorrect,
      orElse: () => question.answers.first,
    );
    final explanation = (question.explanation != null && question.explanation!.isNotEmpty)
        ? question.explanation!
        : 'Bonne réponse ! Continuez sur cette lancée.';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0D1B2A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF00E676).withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E676).withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E676).withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF00E676).withOpacity(0.5)),
                    ),
                    child: const Icon(Icons.check_circle, color: Color(0xFF00E676), size: 26),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'BONNE RÉPONSE',
                        style: TextStyle(
                          color: Color(0xFF00E676),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'Justification',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Correct answer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF00E676).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Color(0xFF00E676), size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        correctAnswer.text,
                        style: const TextStyle(
                          color: Color(0xFF00E676),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Divider
              Container(
                height: 1,
                color: Colors.white.withOpacity(0.07),
              ),
              const SizedBox(height: 14),
              // Explanation text
              Text(
                explanation,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              // Official link
              if (question.officialLink != null && question.officialLink!.isNotEmpty) ...[
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final uri = Uri.parse(question.officialLink!);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.open_in_new, color: Color(0xFF00E5FF), size: 14),
                      SizedBox(width: 6),
                      Text(
                        'Source officielle',
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF00E5FF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              // CTA button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _nextQuestion();
                  },
                  child: const Text(
                    'CONTINUER',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWrongAnswerDialog({String? selectedAnswerText, required VoidCallback onContinue}) {
    final question = _questions[_questionIndex];
    final correctAnswer = question.answers.firstWhere(
      (a) => a.isCorrect,
      orElse: () => question.answers.first,
    );
    final explanation = (question.explanation != null && question.explanation!.isNotEmpty)
        ? question.explanation!
        : 'La bonne réponse est indiquée ci-dessus. Révisez ce point.';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0D1B2A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFF5252).withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF5252).withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF5252).withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFF5252).withOpacity(0.5)),
                    ),
                    child: const Icon(Icons.cancel, color: Color(0xFFFF5252), size: 26),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'MAUVAISE RÉPONSE',
                        style: TextStyle(
                          color: Color(0xFFFF5252),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'Voici la bonne réponse',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Wrong answer (if known)
              if (selectedAnswerText != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5252).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFF5252).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.close, color: Color(0xFFFF5252), size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          selectedAnswerText,
                          style: const TextStyle(
                            color: Color(0xFFFF5252),
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Color(0xFFFF5252),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              // Correct answer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF00E676).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check, color: Color(0xFF00E676), size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        correctAnswer.text,
                        style: const TextStyle(
                          color: Color(0xFF00E676),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                height: 1,
                color: Colors.white.withOpacity(0.07),
              ),
              const SizedBox(height: 14),
              // Explanation
              Text(
                explanation,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),
              // CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.white.withOpacity(0.15)),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    onContinue();
                  },
                  child: const Text(
                    'QUESTION SUIVANTE',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _nextQuestion() {
    _timer?.cancel();

    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
      });
      _startTimer();
      _speakQuestion();
      return;
    }

    _showResult();
  }

  Future<void> _showResult({bool immediateFail = false}) async {
    _timer?.cancel();

    final actualCount = _questions.length;
    final percentage =
        actualCount == 0 ? 0 : (_score / actualCount * 100).toInt();
    final passed = !immediateFail && (_score >= widget.requiredScore);

    await _saveResults(_score, actualCount, passed);

    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          passed ? 'Test reussi !' : 'Test echoue',
          style: TextStyle(
            color: passed ? AppColors.success : AppColors.warning,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_score / $actualCount',
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 24,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              passed
                  ? 'Felicitations ! Vous avez reussi ce test.'
                  : immediateFail
                      ? 'Vous avez fait une erreur, le defi est perdu.'
                      : 'Il faut au moins ${widget.requiredScore}/${_questions.length} pour reussir.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Quitter',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
            ),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _questionIndex = 0;
                _score = 0;
              });
              _startTimer();
              _speakQuestion();
            },
            child: const Text('Recommencer'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveResults(int score, int total, bool passed) async {
    if (total <= 0) return;

    await _progressService.recordTestResult(
      score: score,
      total: total,
      passed: passed,
      permitCode: _selectedPermitCode,
      themeId: widget.themeIdFilter,
    );

    final prefs = await SharedPreferences.getInstance();
    final lastLevelUp = prefs.getInt('last_level_up');
    if (lastLevelUp != null && mounted) {
      await prefs.remove('last_level_up');
      _showLevelUpDialog(lastLevelUp);
    }
  }

  void _showLevelUpDialog(int newLevel) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Level Up',
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: ScaleTransition(
              scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.primaryPurple, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Felicitations !',
                      style: TextStyle(
                        color: AppColors.primaryPurple,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Icon(Icons.stars, color: Colors.amber, size: 80),
                    const SizedBox(height: 20),
                    Text(
                      'VOUS ETES PASSE',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'NIVEAU $newLevel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        newLevel < 5
                            ? 'Conducteur Debutant'
                            : (newLevel < 15
                                ? 'Conducteur Confirme'
                                : 'Expert de la Route'),
                        style: const TextStyle(
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('SUPER !'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMissingImagePlaceholder() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
          SizedBox(height: 10),
          Text(
            'Aucune image associee pour le moment',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionImage(TestQuestion question) {
    Widget buildImage(String path, Widget fallback) {
      if (path.isEmpty) return fallback;
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)));
          },
        );
      }
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    return buildImage(
      question.imagePath,
      buildImage(question.fallbackImagePath, _buildMissingImagePlaceholder()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingQuestions) {
      return Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primaryPurple),
              SizedBox(height: 20),
              Text(
                'Chargement des questions...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Aucune question trouvee',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final question = _questions[_questionIndex];
    final progress = (_questionIndex + 1) / _questions.length;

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
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () {
                            _timer?.cancel();
                            Navigator.pop(context);
                          },
                        ),
                        Expanded(
                          child: Text(
                            widget.challengeTitle ??
                                'Question ${_questionIndex + 1}/${_questions.length}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          'Score: $_score',
                          style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primaryPurple,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _timeLeft <= 3
                      ? AppColors.warning
                      : AppColors.primaryPurple,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(
                      '$_timeLeft secondes',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: AppColors.primaryPurple,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: _buildQuestionImage(question),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          question.question,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 30),
                        ...question.answers.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final answer = entry.value;
                          final letter = ['A', 'B', 'C', 'D'][idx % 4];

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.cardBackground,
                                padding: const EdgeInsets.all(16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: AppColors.primaryPurple
                                        .withOpacity(0.3),
                                  ),
                                ),
                              ),
                              onPressed: () => _answerQuestion(
                                answer.isCorrect,
                                selectedAnswerText: answer.text,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPurple
                                          .withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      letter,
                                      style: const TextStyle(
                                        color: AppColors.primaryPurple,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      answer.text,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
