class ThemeCours {
  final int id;
  final String title;
  final String content;
  final String icon;
  final String pdfPath;

  ThemeCours({
    required this.id,
    required this.title,
    required this.content,
    required this.icon,
    required this.pdfPath,
  });

  static List<ThemeCours> getAllThemes() {
    return [
      ThemeCours(
        id: 1,
        title: 'Chapitre 1',
        content: 'Cours complet du chapitre 1.',
        icon: '1',
        pdfPath: 'assets/cours/chapitre1.pdf',
      ),
      ThemeCours(
        id: 2,
        title: 'Chapitre 2',
        content: 'Cours complet du chapitre 2.',
        icon: '2',
        pdfPath: 'assets/cours/chapitre2.pdf',
      ),
      ThemeCours(
        id: 3,
        title: 'Chapitre 3',
        content: 'Cours complet du chapitre 3.',
        icon: '3',
        pdfPath: 'assets/cours/chapitre3.pdf',
      ),
      ThemeCours(
        id: 4,
        title: 'Chapitre 4',
        content: 'Cours complet du chapitre 4.',
        icon: '4',
        pdfPath: 'assets/cours/chapitre4.pdf',
      ),
      ThemeCours(
        id: 5,
        title: 'Chapitre 5',
        content: 'Cours complet du chapitre 5.',
        icon: '5',
        pdfPath: 'assets/cours/chapitre5.pdf',
      ),
      ThemeCours(
        id: 6,
        title: 'Chapitre 6',
        content: 'Cours complet du chapitre 6.',
        icon: '6',
        pdfPath: 'assets/cours/chapitre6.pdf',
      ),
      ThemeCours(
        id: 7,
        title: 'Chapitre 7',
        content: 'Cours complet du chapitre 7.',
        icon: '7',
        pdfPath: 'assets/cours/chapitre7.pdf',
      ),
      ThemeCours(
        id: 8,
        title: 'Chapitre 8',
        content: 'Cours complet du chapitre 8.',
        icon: '8',
        pdfPath: 'assets/cours/chapitre 8.pdf',
      ),
      ThemeCours(
        id: 9,
        title: 'Chapitre 9',
        content: 'Cours complet du chapitre 9.',
        icon: '9',
        pdfPath: 'assets/cours/chapitre 9.pdf',
      ),
      ThemeCours(
        id: 10,
        title: 'Chapitre 10',
        content: 'Cours complet du chapitre 10.',
        icon: '10',
        pdfPath: 'assets/cours/chapitre 10.pdf',
      ),
      ThemeCours(
        id: 11,
        title: 'Chapitre 11',
        content: 'Cours complet du chapitre 11.',
        icon: '11',
        pdfPath: 'assets/cours/chapitre11.pdf',
      ),
    ];
  }
}
