import 'package:code_route_flutter/core/constants/app_colors.dart';
import 'package:code_route_flutter/data/models/permis_category.dart';
import 'package:code_route_flutter/services/user_progress_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({Key? key}) : super(key: key);

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  final _progressService = UserProgressService();
  final _categories = PermisCategory.getAllCategories();

  bool _isLoading = true;
  String _selectedPermit = 'B';
  bool _voiceEnabled = true;
  bool _autoReadQuestions = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final permit = await _progressService.getSelectedPermitCode();
    if (!mounted) return;
    setState(() {
      _selectedPermit = permit;
      _voiceEnabled = prefs.getBool('settings_voice_enabled') ?? true;
      _autoReadQuestions =
          prefs.getBool('settings_auto_read_questions') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _savePermit(String permitCode) async {
    await _progressService.setSelectedPermitCode(permitCode);
    if (!mounted) return;
    setState(() => _selectedPermit = permitCode);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Categorie de permis mise a jour.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Parametres'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SettingsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Categorie de permis par defaut',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedPermit,
                        dropdownColor: AppColors.cardBackground,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        items: _categories
                            .map(
                              (category) => DropdownMenuItem<String>(
                                value: category.code,
                                child: Text(
                                  '${category.name} - ${category.description}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _savePermit(value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SettingsCard(
                  child: Column(
                    children: [
                      _SwitchRow(
                        title: 'Lecture vocale active',
                        subtitle:
                            'Autoriser les fonctions vocales pendant les tests et les PDF.',
                        value: _voiceEnabled,
                        onChanged: (value) async {
                          await _saveBool('settings_voice_enabled', value);
                          setState(() => _voiceEnabled = value);
                        },
                      ),
                      const Divider(color: Colors.white12),
                      _SwitchRow(
                        title: 'Lecture automatique des questions',
                        subtitle:
                            'Demarrer la lecture vocale des questions des l affichage.',
                        value: _autoReadQuestions,
                        onChanged: (value) async {
                          await _saveBool(
                            'settings_auto_read_questions',
                            value,
                          );
                          setState(() => _autoReadQuestions = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SettingsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'A propos de ce module',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Ces parametres sont conserves localement pour harmoniser l experience d apprentissage, le choix de permis et certains comportements de revision.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;

  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withOpacity(0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: child,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primaryPurple,
        ),
      ],
    );
  }
}
