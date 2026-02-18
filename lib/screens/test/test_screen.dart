import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../widgets/cards/custom_card.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../data/models/question.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({Key? key}) : super(key: key);
  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int _idx = 0;
  String? _selected;
  int _timeLeft = 1800;
  Timer? _timer;

  final List<Question> _questions = List.generate(40, (i) => Question(
    id: 'q$i',
    text: 'À cette intersection, que devez-vous faire ? (Question ${i + 1})',
    theme: ['🚗 Circulation', '👤 Conducteur', '🛣️ Route', '🚶 Usagers'][i % 4],
    reponses: [
      const Reponse(lettre: 'A', text: 'Céder le passage aux véhicules venant de droite'),
      const Reponse(lettre: 'B', text: 'Passer en premier, vous êtes prioritaire'),
      const Reponse(lettre: 'C', text: 'Ralentir et vérifier les arrivées'),
      const Reponse(lettre: 'D', text: 'S\'arrêter complètement avant de continuer'),
    ],
    bonneReponse: i % 2 == 0 ? 'A' : 'C',
    explication: 'La règle de priorité à droite s\'applique ici.',
  ));

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) setState(() => _timeLeft--);
      else t.cancel();
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  String _fmt(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final q = _questions[_idx];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              // HEADER
              CustomCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border, width: 3)),
                    child: Center(child: Text('${_idx + 1}/40', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                  ),
                  const SizedBox(width: 16),
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Test Blanc #1', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    Text('Série officielle 2026', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ]),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(gradient: AppGradients.primary, borderRadius: BorderRadius.circular(12)),
                  child: Text('⏱️ ${_fmt(_timeLeft)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white)),
                ),
              ])),
              const SizedBox(height: 24),

              // QUESTION
              CustomCard(
                padding: EdgeInsets.zero,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    height: 180, width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.bgElevated,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                    ),
                    child: const Center(child: Text('📷 Situation routière', style: TextStyle(color: AppColors.textMuted, fontSize: 16))),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                          child: Text('Question ${_idx + 1}', style: const TextStyle(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w700))),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppColors.bgElevated, borderRadius: BorderRadius.circular(8)),
                          child: Text(q.theme, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600))),
                      ]),
                      const SizedBox(height: 20),
                      Text(q.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3)),
                      const SizedBox(height: 20),
                      ...q.reponses.map((r) {
                        final sel = _selected == r.lettre;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => setState(() => _selected = r.lettre),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.bgElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: sel ? AppColors.primary : Colors.transparent, width: 2),
                              ),
                              child: Row(children: [
                                Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.bgCard, borderRadius: BorderRadius.circular(10)),
                                  child: Center(child: Text(r.lettre, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: sel ? AppColors.white : AppColors.textPrimary))),
                                ),
                                const SizedBox(width: 16),
                                Expanded(child: Text(r.text, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary))),
                              ]),
                            ),
                          ),
                        );
                      }).toList(),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 24),

              // NAVIGATION
              Row(children: [
                Expanded(child: CustomButton(title: '← Précédent', variant: ButtonVariant.secondary, disabled: _idx == 0,
                  onPressed: () { if (_idx > 0) setState(() { _idx--; _selected = null; }); })),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: CustomButton(
                  title: _idx == 39 ? '✅ Terminer' : 'Suivant →',
                  disabled: _selected == null,
                  onPressed: () {
                    if (_selected == null) return;
                    if (_idx == 39) Navigator.pushReplacementNamed(context, '/home');
                    else setState(() { _idx++; _selected = null; });
                  },
                )),
              ]),

              const SizedBox(height: 16),
              // INFO BAR
              CustomCard(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  Column(children: [const Text('RÉPONSES', style: TextStyle(fontSize: 11, color: AppColors.textMuted)), Text('${_idx + 1}/40', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary))]),
                  Column(children: [const Text('THÈME', style: TextStyle(fontSize: 11, color: AppColors.textMuted)), Text(q.theme.split(' ')[0], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary))]),
                  Column(children: [const Text('TEMPS', style: TextStyle(fontSize: 11, color: AppColors.textMuted)), Text(_fmt(_timeLeft), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary))]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
