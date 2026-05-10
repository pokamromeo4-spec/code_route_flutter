import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:code_route_flutter/core/constants/app_colors.dart';
import 'package:code_route_flutter/screens/candidat/registration_pdf_generator.dart';

class CandidatScreen extends StatefulWidget {
  const CandidatScreen({Key? key}) : super(key: key);

  @override
  State<CandidatScreen> createState() => _CandidatScreenState();
}

class _CandidatScreenState extends State<CandidatScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs
  final TextEditingController _nomCtrl = TextEditingController();
  final TextEditingController _prenomCtrl = TextEditingController();
  final TextEditingController _telCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _cniCtrl = TextEditingController();
  final TextEditingController _dateNaissCtrl = TextEditingController();
  final TextEditingController _lieuNaissCtrl = TextEditingController();
  final TextEditingController _nationaliteCtrl = TextEditingController();
  String _categoriePermis = 'B';

  // Pièces stockées
  Uint8List? _cniBytes;
  Uint8List? _photoBytes;
  Uint8List? _certificatBytes;
  
  String? _cniName;
  String? _photoName;
  String? _certificatName;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nomCtrl.text = prefs.getString('candidat_nom') ?? '';
      _prenomCtrl.text = prefs.getString('candidat_prenom') ?? '';
      _telCtrl.text = prefs.getString('candidat_tel') ?? '';
      _emailCtrl.text = prefs.getString('candidat_email') ?? '';
      _cniCtrl.text = prefs.getString('candidat_cni') ?? '';
      _dateNaissCtrl.text = prefs.getString('candidat_date_naiss') ?? '';
      _lieuNaissCtrl.text = prefs.getString('candidat_lieu_naiss') ?? '';
      _nationaliteCtrl.text = prefs.getString('candidat_nationalite') ?? 'Camerounaise';
      _categoriePermis = prefs.getString('candidat_permis') ?? 'B';
      _isLoading = false;
    });
  }

  Future<void> _saveDataLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('candidat_nom', _nomCtrl.text);
    await prefs.setString('candidat_prenom', _prenomCtrl.text);
    await prefs.setString('candidat_tel', _telCtrl.text);
    await prefs.setString('candidat_email', _emailCtrl.text);
    await prefs.setString('candidat_cni', _cniCtrl.text);
    await prefs.setString('candidat_date_naiss', _dateNaissCtrl.text);
    await prefs.setString('candidat_lieu_naiss', _lieuNaissCtrl.text);
    await prefs.setString('candidat_nationalite', _nationaliteCtrl.text);
    await prefs.setString('candidat_permis', _categoriePermis);
  }

  Future<void> _pickImage(String type) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, 
        maxWidth: 1024,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          if (type == 'cni') {
            _cniBytes = bytes;
            _cniName = image.name;
          } else if (type == 'photo') {
            _photoBytes = bytes;
            _photoName = image.name;
          } else if (type == 'certificat') {
            _certificatBytes = bytes;
            _certificatName = image.name;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _generatePdf() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await _saveDataLocally();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        backgroundColor: Color(0xFF0F172A),
        content: Row(
          children: [
            CircularProgressIndicator(color: Color(0xFF00E5FF)),
            SizedBox(width: 16),
            Expanded(child: Text("Génération du document...", style: TextStyle(color: Colors.white))),
          ],
        ),
      ),
    );

    try {
      await RegistrationPdfGenerator.generateAndPrintPdf(
        nom: _nomCtrl.text,
        prenom: _prenomCtrl.text,
        tel: _telCtrl.text,
        email: _emailCtrl.text,
        cni: _cniCtrl.text,
        dateNaiss: _dateNaissCtrl.text,
        lieuNaiss: _lieuNaissCtrl.text,
        nationalite: _nationaliteCtrl.text,
        categorie: _categoriePermis,
        cniBytes: _cniBytes,
        photoBytes: _photoBytes,
        certificatBytes: _certificatBytes,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: Color(0xFF0A0F1E), body: Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF))));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/candidat_bg.jpg',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.6),
              colorBlendMode: BlendMode.darken,
            ),
          ),
          
          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 15),
                      Expanded(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle(Icons.person_outline, 'IDENTITÉ DU CANDIDAT'),
                              const SizedBox(height: 10),
                              _buildGlassPanel(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: _buildTextField('NOM DE NAISSANCE', _nomCtrl, 'NOM')),
                                        const SizedBox(width: 15),
                                        Expanded(child: _buildTextField('PRÉNOM', _prenomCtrl, 'PRÉNOM')),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(child: _buildTextField('DATE DE NAISSANCE', _dateNaissCtrl, 'jj/mm/aaaa', icon: Icons.calendar_today_outlined)),
                                        const SizedBox(width: 15),
                                        Expanded(child: _buildTextField('LIEU DE NAISSANCE', _lieuNaissCtrl, 'Ville')),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(child: _buildTextField('NATIONALITÉ', _nationaliteCtrl, 'Camerounaise')),
                                        const SizedBox(width: 15),
                                        Expanded(child: _buildDropdownField('CATÉGORIE PERMIS')),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(child: _buildTextField('EMAIL', _emailCtrl, 'votre@email.com')),
                                        const SizedBox(width: 15),
                                        Expanded(child: _buildTextField('TÉLÉPHONE', _telCtrl, '+237 ...')),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 15),
                              _buildSectionTitle(Icons.folder_open, 'PIÈCES JUSTIFICATIVES'),
                              const SizedBox(height: 10),
                              Expanded(
                                child: _buildGlassPanel(
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildFileSlot('Pièce d\'Identité (CNI)', 'VÉRIFICATION D\'IDENTITÉ', _cniBytes != null, () => _pickImage('cni')),
                                      _buildFileSlot('Photo Récente', 'PORTRAIT CANDIDAT', _photoBytes != null, () => _pickImage('photo')),
                                      _buildFileSlot('Certificat Médical', 'OPTIONNEL', _certificatBytes != null, () => _pickImage('certificat')),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildValidateButton(),
                              const SizedBox(height: 10),
                              const Center(
                                child: Text(
                                  '⚠ LA VALIDATION IMPLIQUE L\'ACCEPTATION DES PROTOCOLES OFFICIELS.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Color(0xFFFCA5A5), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }
              ),
            ),
          ),
          
          // Decoration: Top line
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 2,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0xFF00E5FF), Colors.transparent],
                ),
              ),
            ),
          ),
          
          // Decoration: Top dot
          Positioned(
            top: 40,
            left: 10,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF00E5FF),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0xFF00E5FF), blurRadius: 10, spreadRadius: 2)],
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 13,
            child: Container(
              width: 2,
              height: 100,
              color: const Color(0xFF00E5FF).withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'DOSSIER D\'INSCRIPTION ',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1),
            ),
            const Text(
              'OFFICIEL',
              style: TextStyle(color: Color(0xFF00E5FF), fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'SYSTEM_STATUS: READY // VERIFICATION_REQUIRED',
          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00E5FF), size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1),
        ),
      ],
    );
  }

  Widget _buildGlassPanel({required Widget child, EdgeInsets padding = const EdgeInsets.all(15)}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 13),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (icon != null) Icon(icon, color: Colors.white.withOpacity(0.4), size: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _categoriePermis,
              dropdownColor: const Color(0xFF1E293B),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF00E5FF), size: 18),
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              isExpanded: true,
              onChanged: (val) => setState(() => _categoriePermis = val!),
              items: ['A', 'B', 'C', 'D'].map((c) => DropdownMenuItem(value: c, child: Text('CATEGORIE $c'))).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileSlot(String title, String subtitle, bool isDone, VoidCallback onTap) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              title.contains('Photo') ? Icons.person_outline : (title.contains('Médical') ? Icons.medical_services_outlined : Icons.badge_outlined),
              color: Colors.white.withOpacity(0.4),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDone ? const Color(0xFF1E293B) : const Color(0xFF00E5FF),
                foregroundColor: isDone ? Colors.white70 : Colors.black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: Row(
                children: [
                  Text(isDone ? 'RE-UPLOAD' : 'JOIN', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 6),
                  Icon(isDone ? Icons.refresh : Icons.file_upload_outlined, size: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidateButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _generatePdf,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: const BorderSide(color: Color(0xFF00E5FF), width: 2),
          ),
        ).copyWith(
          backgroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.pressed)) return const Color(0xFF00E5FF).withOpacity(0.2);
            return const Color(0xFF0F172A).withOpacity(0.8);
          }),
        ),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.power_settings_new_rounded, color: Color(0xFF00E5FF), size: 24),
              SizedBox(width: 12),
              Text(
                'VALIDER LE DOSSIER',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
