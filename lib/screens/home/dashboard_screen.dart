import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/utils/responsive_utils.dart';
import '../../widgets/cards/custom_card.dart';
import '../../widgets/cards/stat_card.dart';
import '../../widgets/cards/progress_bar.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final progressData = [
      {'theme': '🚗 Circulation routière', 'score': 0.92, 'color': AppColors.success},
      {'theme': '👤 Le conducteur', 'score': 0.88, 'color': AppColors.success},
      {'theme': '🛣️ La route', 'score': 0.76, 'color': AppColors.warning},
      {'theme': '🚶 Autres usagers', 'score': 0.71, 'color': AppColors.warning},
      {'theme': '🔧 Mécanique', 'score': 0.62, 'color': AppColors.danger},
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 16),
              const Text('Bon retour parmi nous ! 👋', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              const Text('Tableau de bord', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 32),

              // 4 STATS
              LayoutBuilder(builder: (ctx, c) {
                final n = isDesktop ? 4 : 2;
                final w = (c.maxWidth - 12.0 * (n - 1)) / n;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  SizedBox(width: w, child: const StatCard(icon: '📊', label: 'Taux de réussite', value: '87%', subtitle: '35/40 en moyenne', badge: '+12%', badgeColor: AppColors.primary)),
                  SizedBox(width: w, child: const StatCard(icon: '✅', label: 'Tests réussis', value: '18', subtitle: 'Sur 25 passés', badge: '+3', badgeColor: AppColors.success)),
                  SizedBox(width: w, child: const StatCard(icon: '🎯', label: 'Questions faibles', value: '24', subtitle: 'À revoir en priorité')),
                  SizedBox(width: w, child: const StatCard(icon: '🔥', label: 'Série en cours', value: '7 jours', subtitle: 'Continue comme ça !')),
                ]);
              }),
              const SizedBox(height: 24),

              // PROGRESSION
              CustomCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Progression par thème', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  TextButton(onPressed: () {}, child: const Text('Voir tout →', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 24),
                ...progressData.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: ProgressBar(label: d['theme'] as String, value: d['score'] as double, color: d['color'] as Color),
                )),
              ])),
              const SizedBox(height: 24),

              // NIVEAU VIOLET
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppGradients.purple,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.24), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                padding: const EdgeInsets.all(32),
                child: Column(children: [
                  const Text('🏆', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  const Text('Niveau 12', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: AppColors.white)),
                  const SizedBox(height: 8),
                  const Text('Conducteur Confirmé', style: TextStyle(fontSize: 16, color: AppColors.white)),
                  const SizedBox(height: 24),
                  Container(
                    height: 8,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                    child: const FractionallySizedBox(
                      widthFactor: 0.65, alignment: Alignment.centerLeft,
                      child: DecoratedBox(decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.all(Radius.circular(4)))),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('6500 / 10000 XP', style: TextStyle(fontSize: 13, color: AppColors.white)),
                ]),
              ),
              const SizedBox(height: 32),

              // ACTIONS RAPIDES
              const Text('Actions rapides', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 16),
              LayoutBuilder(builder: (ctx, c) {
                final n = isDesktop ? 4 : 2;
                final w = (c.maxWidth - 12.0 * (n - 1)) / n;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  SizedBox(width: w, child: _ActionCard(icon: '🎯', label: 'Nouveau test', onTap: () => Navigator.pushNamed(context, '/test'))),
                  SizedBox(width: w, child: _ActionCard(icon: '📚', label: 'Révision thème', onTap: () {})),
                  SizedBox(width: w, child: _ActionCard(icon: '❌', label: 'Questions ratées', onTap: () {})),
                  SizedBox(width: w, child: _ActionCard(icon: '⚡', label: 'Défi du jour', onTap: () {})),
                ]);
              }),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String icon; final String label; final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => CustomCard(
    onTap: onTap, padding: const EdgeInsets.all(20),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(icon, style: const TextStyle(fontSize: 32)),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary), textAlign: TextAlign.center),
    ]),
  );
}
