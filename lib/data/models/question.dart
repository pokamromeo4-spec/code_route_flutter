class Reponse {
  final String lettre;
  final String text;
  const Reponse({required this.lettre, required this.text});
}

class Question {
  final String id;
  final String text;
  final String? imageUrl;
  final String theme;
  final List<Reponse> reponses;
  final String bonneReponse;
  final String explication;

  const Question({
    required this.id,
    required this.text,
    this.imageUrl,
    required this.theme,
    required this.reponses,
    required this.bonneReponse,
    required this.explication,
  });

  bool estCorrect(String lettre) => lettre == bonneReponse;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'] ?? '',
        text: json['text'] ?? '',
        imageUrl: json['imageUrl'],
        theme: json['theme'] ?? '',
        reponses: (json['reponses'] as List?)
                ?.map((r) => Reponse(lettre: r['lettre'], text: r['text']))
                .toList() ?? [],
        bonneReponse: json['bonneReponse'] ?? 'A',
        explication: json['explication'] ?? '',
      );
}
