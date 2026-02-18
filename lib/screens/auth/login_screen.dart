import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/utils/responsive_utils.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/cards/custom_card.dart';
import '../../widgets/inputs/custom_input.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _emailErr, _passErr;

  bool _validate() {
    setState(() { _emailErr = null; _passErr = null; });
    bool ok = true;
    if (_emailCtrl.text.isEmpty || !_emailCtrl.text.contains('@')) { setState(() => _emailErr = 'Email invalide'); ok = false; }
    if (_passCtrl.text.length < 6) { setState(() => _passErr = 'Minimum 6 caractères'); ok = false; }
    return ok;
  }

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.getPadding(context), vertical: 32),
              child: Container(
                constraints: BoxConstraints(maxWidth: isDesktop ? 500 : double.infinity),
                child: Column(children: [
                  // LOGO
                  Container(
                    width: 100, height: 100,
                    decoration: const BoxDecoration(gradient: AppGradients.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.directions_car, size: 48, color: AppColors.white),
                  ),
                  const SizedBox(height: 24),
                  const Text('Code de la Route',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  const Text('Connectez-vous pour continuer',
                    style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 48),

                  CustomCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Connexion', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 24),
                      CustomInput(label: 'Adresse email', placeholder: 'exemple@email.com', controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress, errorText: _emailErr,
                        prefixIcon: const Icon(Icons.mail, color: AppColors.textMuted)),
                      CustomInput(label: 'Mot de passe', placeholder: '••••••••', controller: _passCtrl,
                        obscureText: true, errorText: _passErr,
                        prefixIcon: const Icon(Icons.lock, color: AppColors.textMuted)),
                      const SizedBox(height: 8),
                      CustomButton(
                        title: 'Se connecter', loading: auth.isLoading, width: double.infinity,
                        onPressed: () async {
                          if (!_validate()) return;
                          final ok = await auth.login(_emailCtrl.text, _passCtrl.text);
                          if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
                          else if (mounted && auth.error != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error!), backgroundColor: AppColors.danger));
                        },
                      ),
                    ]),
                  ),

                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('Pas encore de compte ? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      child: const Text('S\'inscrire', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
