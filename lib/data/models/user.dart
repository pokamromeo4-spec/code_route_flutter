class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final int niveau;
  final int xp;
  final int xpProchainNiveau;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.niveau = 1,
    this.xp = 0,
    this.xpProchainNiveau = 1000,
  });

  String get nomComplet => '$prenom $nom';
  String get initiale => prenom.isNotEmpty ? prenom[0].toUpperCase() : 'U';
  double get progressionXP => xp / xpProchainNiveau;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] ?? '',
        nom: json['nom'] ?? '',
        prenom: json['prenom'] ?? '',
        email: json['email'] ?? '',
        niveau: json['niveau'] ?? 1,
        xp: json['xp'] ?? 0,
        xpProchainNiveau: json['xpProchainNiveau'] ?? 1000,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'nom': nom, 'prenom': prenom,
        'email': email, 'niveau': niveau,
        'xp': xp, 'xpProchainNiveau': xpProchainNiveau,
      };
}
