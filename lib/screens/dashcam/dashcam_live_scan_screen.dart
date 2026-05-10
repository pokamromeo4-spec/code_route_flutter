import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:code_route_flutter/screens/dashcam/scan_result_overlay.dart';
import 'package:code_route_flutter/models/scan_result.dart';
import 'dart:math';

class DashcamLiveScanScreen extends StatefulWidget {
  const DashcamLiveScanScreen({Key? key}) : super(key: key);

  @override
  State<DashcamLiveScanScreen> createState() => _DashcamLiveScanScreenState();
}

class _DashcamLiveScanScreenState extends State<DashcamLiveScanScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _isProcessing = false;
  String _statusText = 'SYSTÈME D\'ANALYSE PRÊT';

  final List<ScanResult> _mockResults = [
    ScanResult(
      title: 'PANNEAU D\'INTERDICTION',
      description: 'B0 : Circulation interdite à tout véhicule dans les deux sens.',
      dangerLevel: 'ÉLEVÉ',
      advice: 'Ne pas s\'engager sur cette voie.',
      icon: Icons.warning_amber_rounded,
    ),
    ScanResult(
      title: 'STOP',
      description: 'AB4 : Arrêt obligatoire à l\'intersection.',
      dangerLevel: 'CRITIQUE',
      advice: 'Marquez un arrêt complet avant la ligne.',
      icon: Icons.pan_tool_rounded,
      iconColor: Colors.red,
    ),
    ScanResult(
      title: 'LIMITATION DE VITESSE',
      description: 'B14 : Interdiction de dépasser les 50 km/h.',
      dangerLevel: 'MODÉRÉ',
      advice: 'Adaptez votre vitesse à la zone urbaine.',
      icon: Icons.speed_rounded,
      iconColor: Colors.blue,
    ),
    ScanResult(
      title: 'SENS INTERDIT',
      description: 'B1 : Interdiction d\'entrer dans cette rue.',
      dangerLevel: 'ÉLEVÉ',
      advice: 'Cherchez un itinéraire alternatif.',
      icon: Icons.do_not_disturb_on_rounded,
      iconColor: Colors.red,
    ),
  ];
  
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }
  
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _startScan() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    
    if (image != null) {
      setState(() {
        _isProcessing = true;
        _statusText = 'ANALYSE NEURONALE EN COURS...';
      });
      
      await Future.delayed(const Duration(seconds: 3));
      
      if (mounted) {
        final randomResult = _mockResults[Random().nextInt(_mockResults.length)];
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => ScanResultOverlay(result: randomResult),
        );
      }
      
      setState(() {
        _isProcessing = false;
        _statusText = 'OBJET IDENTIFIÉ';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Simulated Camera View (Placeholder)
          Positioned.fill(
            child: Container(
              color: const Color(0xFF020617),
              child: Center(
                child: Icon(Icons.camera_alt, color: Colors.white.withOpacity(0.05), size: 100),
              ),
            ),
          ),
          
          // Scanning UI Overlay
          _buildScanningOverlay(),
          
          // Top Indicators
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: _buildTopUI(),
          ),
          
          // Bottom Controls
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: _buildBottomUI(),
          ),
        ],
      ),
    );
  }

  Widget _buildScanningOverlay() {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Stack(
          children: [
            // Laser Line
            Positioned(
              top: MediaQuery.of(context).size.height * _ctrl.value,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.8), blurRadius: 10, spreadRadius: 2),
                  ],
                  gradient: LinearGradient(
                    colors: [Colors.transparent, const Color(0xFF00E5FF), Colors.transparent],
                  ),
                ),
              ),
            ),
            
            // Corner Brackets
            _buildBracket(Alignment.topLeft),
            _buildBracket(Alignment.topRight),
            _buildBracket(Alignment.bottomLeft),
            _buildBracket(Alignment.bottomRight),
          ],
        );
      },
    );
  }

  Widget _buildBracket(Alignment align) {
    return Align(
      alignment: align,
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            border: Border(
              top: align.y < 0 ? const BorderSide(color: Color(0xFF00E5FF), width: 3) : BorderSide.none,
              bottom: align.y > 0 ? const BorderSide(color: Color(0xFF00E5FF), width: 3) : BorderSide.none,
              left: align.x < 0 ? const BorderSide(color: Color(0xFF00E5FF), width: 3) : BorderSide.none,
              right: align.x > 0 ? const BorderSide(color: Color(0xFF00E5FF), width: 3) : BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopUI() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildStatBox('AI_LINK', 'STABLE'),
        _buildStatBox('DATA_STREAM', 'ONLINE'),
        _buildStatBox('OBJECTS', 'SCANNING'),
      ],
    );
  }

  Widget _buildStatBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 8, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 9, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildBottomUI() {
    return Column(
      children: [
        Text(
          _statusText,
          style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _isProcessing ? null : _startScan,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF00E5FF), width: 4),
              boxShadow: [
                BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.3), blurRadius: 20),
              ],
            ),
            child: Center(
              child: _isProcessing 
                ? const CircularProgressIndicator(color: Color(0xFF00E5FF))
                : const Icon(Icons.camera_rounded, color: Colors.white, size: 40),
            ),
          ),
        ),
        const SizedBox(height: 20),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ANNULER', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
