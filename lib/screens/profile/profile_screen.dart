import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../widgets/cards/custom_card.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const SizedBox(height: 32),
              // AVATAR
              Container(
                width: 100, height: 100,
                decoration: const BoxDecoration(gradient: AppGradients.primary, shape: BoxShape.circle),
                child: Center(child: Text(user?.initiale ?? 'U',
                  style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w700, color: AppColors.white))),
              ),
              const SizedBox(height: 16),
              Text(user?.nomComplet ?? 'Utilisateur',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(user?.email ?? '',
                style: const TextStyle(fontSize: 16, color: AppColors.textMuted)),
              const SizedBox(height: 48),

              // MENU
              CustomCard(child: Column(children: [
                _MenuItem(icon: Icons.person, title: 'Modifier le profil', onTap: () {}),
                const Divider(color: AppColors.border, height: 1),
                _MenuItem(icon: Icons.notifications, title: 'Notifications', onTap: () {}),
                const Divider(color: AppColors.border, height: 1),
                _MenuItem(icon: Icons.bar_chart, title: 'Statistiques détaillées', onTap: () {}),
                const Divider(color: AppColors.border, height: 1),
                _MenuItem(icon: Icons.settings, title: 'Paramètres', onTap: () {}),
              ])),
              const SizedBox(height: 32),

              // DÉCONNEXION
              CustomButton(
                title: 'Se déconnecter',
                variant: ButtonVariant.danger,
                width: double.infinity,
                icon: const Icon(Icons.logout, color: AppColors.white),
                onPressed: () { auth.logout(); Navigator.pushReplacementNamed(context, '/login'); },
              ),
              const SizedBox(height: 24),
              const Text('Version 1.0.0', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon; final String title; final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(children: [
        Icon(icon, color: AppColors.textPrimary),
        const SizedBox(width: 16),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
        const Icon(Icons.chevron_right, color: AppColors.textMuted),
      ]),
    ),
  );
}
