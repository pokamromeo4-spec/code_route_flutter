import 'question.dart';

class TestSession {
  final String id;
  final String permisType;
  final List<Question> questions;
  final Map<String, String> reponses;
  final int? score;
  final DateTime startedAt;
  final DateTime? finishedAt;

  TestSession({
    required this.id,
    required this.permisType,
    required this.questions,
    this.reponses = const {},
    this.score,
    DateTime? startedAt,
    this.finishedAt,
  }) : startedAt = startedAt ?? DateTime.now();

  int get totalQuestions => questions.length;
  int get nombreReponses => reponses.length;
  bool get isTermine => finishedAt != null;
  bool get isReussi => score != null && score! >= 35;

  int calculerScore() {
    int bonnes = 0;
    for (var q in questions) {
      if (reponses[q.id] != null && q.estCorrect(reponses[q.id]!)) bonnes++;
    }
    return bonnes;
  }

  TestSession ajouterReponse(String questionId, String lettre) {
    final newReponses = Map<String, String>.from(reponses);
    newReponses[questionId] = lettre;
    return copyWith(reponses: newReponses);
  }

  TestSession terminer() => copyWith(score: calculerScore(), finishedAt: DateTime.now());

  TestSession copyWith({
    String? id, String? permisType, List<Question>? questions,
    Map<String, String>? reponses, int? score,
    DateTime? startedAt, DateTime? finishedAt,
  }) => TestSession(
    id: id ?? this.id,
    permisType: permisType ?? this.permisType,
    questions: questions ?? this.questions,
    reponses: reponses ?? this.reponses,
    score: score ?? this.score,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
  );
}
