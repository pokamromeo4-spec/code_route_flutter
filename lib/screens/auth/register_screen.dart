import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/utils/responsive_utils.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/cards/custom_card.dart';
import '../../widgets/inputs/custom_input.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  Map<String, String?> _errors = {};

  @override
  void dispose() {
    _nomCtrl.dispose(); _prenomCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose(); super.dispose();
  }

  bool _validate() {
    _errors = {};
    if (_nomCtrl.text.isEmpty) _errors['nom'] = 'Requis';
    if (_prenomCtrl.text.isEmpty) _errors['prenom'] = 'Requis';
    if (!_emailCtrl.text.contains('@')) _errors['email'] = 'Email invalide';
    if (_passCtrl.text.length < 6) _errors['pass'] = 'Minimum 6 caractères';
    if (_passCtrl.text != _confirmCtrl.text) _errors['confirm'] = 'Mots de passe différents';
    setState(() {});
    return _errors.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(alignment: Alignment.centerLeft,
                child: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context))),
            ),
            Expanded(child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.getPadding(context)),
              child: Center(child: Container(
                constraints: BoxConstraints(maxWidth: isDesktop ? 500 : double.infinity),
                child: Column(children: [
                  const Text('Créer un compte',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  const Text('Commencez votre apprentissage gratuitement',
                    style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  CustomCard(child: Column(children: [
                    CustomInput(label: 'Nom', placeholder: 'Votre nom', controller: _nomCtrl, errorText: _errors['nom'], prefixIcon: const Icon(Icons.person, color: AppColors.textMuted)),
                    CustomInput(label: 'Prénom', placeholder: 'Votre prénom', controller: _prenomCtrl, errorText: _errors['prenom'], prefixIcon: const Icon(Icons.person, color: AppColors.textMuted)),
                    CustomInput(label: 'Email', placeholder: 'exemple@email.com', controller: _emailCtrl, keyboardType: TextInputType.emailAddress, errorText: _errors['email'], prefixIcon: const Icon(Icons.mail, color: AppColors.textMuted)),
                    CustomInput(label: 'Mot de passe', placeholder: '••••••••', controller: _passCtrl, obscureText: true, errorText: _errors['pass'], prefixIcon: const Icon(Icons.lock, color: AppColors.textMuted)),
                    CustomInput(label: 'Confirmer', placeholder: '••••••••', controller: _confirmCtrl, obscureText: true, errorText: _errors['confirm'], prefixIcon: const Icon(Icons.lock, color: AppColors.textMuted)),
                    CustomButton(
                      title: 'Créer mon compte', loading: auth.isLoading, width: double.infinity,
                      onPressed: () async {
                        if (!_validate()) return;
                        final ok = await auth.register({'nom': _nomCtrl.text, 'prenom': _prenomCtrl.text, 'email': _emailCtrl.text, 'password': _passCtrl.text});
                        if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
                      },
                    ),
                  ])),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('Déjà un compte ? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                    TextButton(onPressed: () => Navigator.pop(context),
                      child: const Text('Se connecter', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16))),
                  ]),
                ]),
              )),
            )),
          ]),
        ),
      ),
    );
  }
}
