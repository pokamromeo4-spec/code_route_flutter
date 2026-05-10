
import 'package:flutter/material.dart';
import 'package:code_route_flutter/screens/guides/guide_detail_screen.dart';

class GuideItem {
  final String title;
  final IconData icon;
  final Color themeColor;
  final String? content;
  final String? actionLink;
  final String? actionText;

  GuideItem({
    required this.title,
    required this.icon,
    required this.themeColor,
    this.content,
    this.actionLink,
    this.actionText,
  });
}

class GuidesScreen extends StatelessWidget {
  GuidesScreen({Key? key}) : super(key: key);

  final List<GuideItem> guides = [
    GuideItem(
      title: "1. TOUS LES PANNEAUX",
      icon: Icons.traffic_rounded,
      themeColor: const Color(0xFF00E5FF),
      content: '''🔺 Panneaux de danger (triangulaires)
👉 Ils annoncent un danger à venir (Ex: Virage dangereux, route glissante, passage d’animaux, travaux).

⛔ Panneaux d’interdiction (ronds rouges)
👉 Ils interdisent une action stricte (Ex: Sens interdit, interdiction de dépasser, limitation de vitesse).
Ne pas les respecter est une infraction grave.

🔵 Panneaux d’obligation (ronds bleus)
👉 Ils imposent une action (Ex: Tourner à droite, Sens obligatoire, piste cyclable).

🟩 Panneaux d’indication (carrés ou rectangles)
👉 Donnent des informations utiles (Ex: Hôpital, Parking, station-service).

💡 Astuce : Fais un quiz de reconnaissance rapide régulièrement !''',
    ),
    GuideItem(
      title: "2. COMMENT S'INSCRIRE",
      icon: Icons.app_registration_rounded,
      themeColor: const Color(0xFFFF77B5),
      content: '''✅ 1. Conditions pour s’inscrire

Avant même de commencer, tu dois remplir ces conditions :

Âge minimum :
18 ans pour le permis voiture (catégorie B)
16 ans pour moto (A1, A)
Être physiquement apte (visite médicale parfois exigée)
Avoir une pièce d’identité valide
Savoir lire et comprendre (pour le code)

📄 2. Documents à fournir

Pour constituer ton dossier, il faut généralement :

Une photocopie de la CNI ou passeport
Photos d’identité
Un formulaire d’inscription
Un certificat médical (dans certains cas)
Une quittance de paiement

👉 Ces documents sont indispensables pour ouvrir ton dossier

🏫 3. Inscription dans une auto-école

C’est obligatoire dans la plupart des cas :

Choisir une auto-école agréée
Payer les frais de formation
S’inscrire officiellement

👉 L’auto-école va te guider jusqu’à l’examen

📚 4. Formation obligatoire

Tu dois suivre deux types de formation :

🔹 Formation théorique (code de la route)
Panneaux
Priorités
Règles de circulation
Sécurité routière
🔹 Formation pratique
Conduite réelle avec moniteur
Manœuvres (créneau, stationnement…)

📝 5. Les examens

Pour obtenir ton permis, tu dois réussir :

✔️ Examen théorique (code)
Questions sur le code de la route
✔️ Examen pratique
Conduite devant un examinateur

👉 Tu dois réussir le code avant de passer la conduite

🚗 6. Les catégories de permis

Selon ce que tu veux conduire :

A / A1 → moto
B → voiture (le plus courant)
C → camion
D → transport en commun

👉 Chaque catégorie correspond à un type de véhicule

💰 7. Coût du permis (approximation)

Les prix varient selon les auto-écoles :

En général : 150 000 à 300 000 FCFA
Peut augmenter selon :
la ville
le nombre d’heures de conduite

⏳ 8. Durée d’obtention
En moyenne : 1 à 3 mois
Ça dépend :
de ton niveau
des dates d’examen

⚠️ 9. Points importants à savoir
Le permis est obligatoire pour conduire
Il est valable 10 ans (catégorie B)
Conduire sans permis = amende + problèmes judiciaires''',
    ),
    GuideItem(
      title: "3. LE CRÉNEAU",
      icon: Icons.local_parking_rounded,
      themeColor: const Color(0xFF39FF14),
      content: '''🚗 Le créneau est la manœuvre la plus redoutée, mais tout est question de repères et de calme !

1. Signaler son intention
Met immédiatement le clignotant pour prévenir ceux derrière toi.

2. Se positionner
Arrête-toi bien droit et parallèle, à environ 50 cm du véhicule devant la place vide.

3. Première étape de recul
Recule en ligne droite. Arrête-toi dès que tes roues arrière se situent au niveau de l'arrière de l'autre voiture.

4. Braquer à fond
Braque à fond ton volant vers le trottoir et recule très doucement en contrôlant bien tes rétroviseurs.

5. Contre-braquer
Quand ton véhicule est incliné à 45° par rapport à la route (ton montant droit s'aligne avec le feu arrière de la voiture garée derrière), braque à fond dans l'autre sens en reculant.

6. Ajuster
Termine de t'aligner doucement et vérifie que tu ne gênes pas les autres pour sortir.''',
    ),
    GuideItem(
      title: "4. COMPORTEMENT EXAMENS",
      icon: Icons.psychology_rounded,
      themeColor: const Color(0xFF00E5FF),
      content: '''📝 Lors de l'examen THÉORIQUE (Code) :
✔️ Lis chaque mot de la question attentivement.
✔️ Ne va pas trop vite, prends le temps d'observer toute la photo/vidéo.
✔️ Fais attention aux pièges cachés (panneaux de loin, véhicules dans les rétros).
✔️ Pense toujours "SÉCURITÉ" = La réponse qui favorise la prudence est souvent la bonne !

🚘 Lors de l'examen PRATIQUE (Conduite) :
✔️ Regarde tout le temps loin devant pour anticiper les dangers.
✔️ Montre bien à l'examinateur que tu fais tes contrôles (mirroirs, angles morts).
✔️ Reste toujours calme, l'inspecteur n'est pas ton ennemi, il note seulement ta conduite en sécurité.

❌ Évite formellement les FAUTES ÉLIMINATOIRES :
- Ne pas marquer l'arrêt total au STOP.
- Pénétrer dans un sens interdit.
- Refuser une priorité à droite ou ignorer un piéton.
- Perdre la maîtrise totale du véhicule.''',
    ),
    GuideItem(
      title: "5. CANDIDAT LIBRE",
      icon: Icons.badge_rounded,
      themeColor: const Color(0xFFFF77B5),
      content: '''🧑‍🎓 Passer son code en "Candidat Libre" permet d'économiser de l'argent et du temps !

1️⃣ Apprendre de manière autonome
Apprends les règles, entraîne-toi intensément sur les QCM de cette application. Comprends POURQUOI une réponse est vraie plutôt que d'apprendre par cœur.

2️⃣ Obtenir le numéro NEPH
Inscris-toi sur le portail officiel de l'ANTS (gratuit) pour obtenir ce numéro identifiant obligatoire avant de passer son code.

3️⃣ Choisir son centre d'examen
Réserve une place directement en ligne chez un opérateur agréé privé (La Poste, SGS, Bureau Veritas...).
La présentation à l'examen coûte un montant fixe (ex: 30€ en France).

4️⃣ Le jour J
Apporte avec toi ta convocation imprimée et ta pièce d'identité valide, et c'est parti pour l'examen !''',
    ),
    GuideItem(
      title: "6. LORS DE LA PRATIQUE",
      icon: Icons.drive_eta_rounded,
      themeColor: const Color(0xFF39FF14),
      content: '''🚘 Avant même de prendre la route :
Il est impératif de vérifier :
- Les freins
- Les pneumatiques (usure et pression)
- Les rétroviseurs et le réglage du siège

🛣️ Pendant la conduite :
- Respecte toujours strictement la limitation de vitesse indiquée.
- Garde une distance de sécurité (au moins 2 secondes entre toi et le véhicule de devant).
- L'utilisation du clignotant est primordiale à chaque changement de ligne, stationnement, ou dépassement.

🧠 Philosophie : "Je ne suis pas seul sur la route !"
- Sois tolérant avec les erreurs des autres conducteurs.
- Reste bien concentré sur la route, ne te laisse pas distraire.''',
    ),
    GuideItem(
      title: "7. DÉLAIS RÉSULTATS",
      icon: Icons.hourglass_top_rounded,
      themeColor: const Color(0xFF00E5FF),
      content: '''⏳ Combien de temps dois-je attendre avant de célébrer ?

📖 L'Épreuve Théorique (Code) :
Les résultats sont ultra rapides !
Aujourd'hui, si vous passez le code chez un opérateur agréé (via tablette), vous recevez très souvent les résultats par mail dans les 2 à 48 heures maximum suivant le passage de l'épreuve. Ne paniquez pas si le mail tarde quelques heures.

🚗 L'Épreuve Pratique (Conduite) :
L'inspecteur ne donne virtuellement plus le résultat de manière orale à la fin de l'examen pour éviter les conflits.
Il faudra consulter le résultat sur le site officiel de la Sécurité Routière généralement après un délai de 48 heures ouvrées (attention, les week-ends et jours fériés ne comptent pas). 
Si vous avez "FAVORABLE", félicitations, le document PDF vaut office de permis provisoire en attendant le vrai !''',
    ),
    GuideItem(
      title: "8. THÈMES OFFICIELS",
      icon: Icons.gavel_rounded,
      themeColor: const Color(0xFFFF77B5),
      content: '''Le code de la route s'articule autour de 3 piliers essentiels que vous devez toujours avoir en tête :

🛡️ 1. Sécurité
L'objectif central est de protéger les vies et éviter les accidents par tous les moyens. C'est l'essence même de l'existence de ces règles.

⚖️ 2. Respect mutuel
C'est le respect inconditionnel envers les autres usagers, particulièrement envers la catégorie vulnérable des "usagers fragiles" (piétons, cyclistes, enfants).

🚦 3. Organisation
La bonne fluidité et la compréhension de la circulation, où agir avec bon sens permet de ne bloquer ni l'économie, ni soi-même.''',
    ),
    GuideItem(
      title: "9. CHAINE YOUTUBE",
      icon: Icons.play_circle_fill_rounded,
      themeColor: const Color(0xFF39FF14),
      content: '''🎥 Rejoins vite la chaîne YouTube officielle de l'application !

Apprendre grâce au texte c'est bien, mais voir des situations animées ou en vidéo, c'est encore plus puissant pour le cerveau !

Sur notre chaîne, nous traiterons :
- Les situations complexes à l'intersection reconstituées en 3D
- Des astuces et secrets sur les examens pratiques dévoilés par d'anciens inspecteurs
- Des séances de "Code Blanc" en situation chronométrée
- Des tutoriels de manœuvres, comme le créneau en 5 étapes infaillibles !

Reste bien à l'affût des prochaines notifications dans l'application pour notre première grande vidéo !''',
      actionLink: "https://www.youtube.com/",
      actionText: "Aller sur notre chaîne YouTube",
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
                    children: [
                      const SizedBox(height: 10),
                      _buildTitleSection(),
                      const SizedBox(height: 30),
                      _buildGridContainer(),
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
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 30,
          child: Text(
            'Bienvenue à bord !',
            style: TextStyle(
              color: Colors.white.withOpacity(0.04),
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
            maxLines: 1,
          ),
        ),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 30, height: 1, color: const Color(0xFF00E5FF).withOpacity(0.5)),
                const SizedBox(width: 10),
                Text(
                  'SYSTEM MODULES',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(width: 10),
                Container(width: 30, height: 1, color: const Color(0xFF00E5FF).withOpacity(0.5)),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'LES GUIDES',
              style: const TextStyle(
                color: Color(0xFF00E5FF),
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'KNOWLEDGE TRANSMISSION PROTOCOL',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 3.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridContainer() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Corner accents
            Positioned(top: 20, left: 0, child: Container(width: 2, height: 20, color: const Color(0xFF00E5FF))),
            Positioned(top: 0, left: 20, child: Container(width: 20, height: 2, color: const Color(0xFF00E5FF))),
            Positioned(top: 20, right: 0, child: Container(width: 2, height: 20, color: const Color(0xFF00E5FF))),
            Positioned(top: 0, right: 20, child: Container(width: 20, height: 2, color: const Color(0xFF00E5FF))),
            Positioned(bottom: 20, left: 0, child: Container(width: 2, height: 20, color: const Color(0xFF00E5FF))),
            Positioned(bottom: 0, left: 20, child: Container(width: 20, height: 2, color: const Color(0xFF00E5FF))),
            Positioned(bottom: 20, right: 0, child: Container(width: 2, height: 20, color: const Color(0xFF00E5FF))),
            Positioned(bottom: 0, right: 20, child: Container(width: 20, height: 2, color: const Color(0xFF00E5FF))),
            
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 10),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 30,
                  childAspectRatio: 0.7, // Ratio for icon + text below
                ),
                itemCount: guides.length,
                itemBuilder: (context, index) {
                  return _buildGuideItem(context, guides[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideItem(BuildContext context, GuideItem guide) {
    return GestureDetector(
      onTap: () {
        if (guide.content != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GuideDetailScreen(
                title: guide.title,
                content: guide.content!,
                icon: guide.icon,
                iconColor: guide.themeColor,
                actionLink: guide.actionLink,
                actionText: guide.actionText,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Le contenu de ce guide arrive bientôt !")),
          );
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0A0F1E), // Darker inner circle
              border: Border.all(
                color: guide.themeColor.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: guide.themeColor.withOpacity(0.2),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                guide.icon,
                color: guide.themeColor,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            guide.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
