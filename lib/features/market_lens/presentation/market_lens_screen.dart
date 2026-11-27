// KALI — Market Lens Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';

class MarketLensScreen extends ConsumerStatefulWidget {
  const MarketLensScreen({super.key});
  @override
  ConsumerState<MarketLensScreen> createState() => _MarketLensScreenState();
}

class _MarketLensScreenState extends ConsumerState<MarketLensScreen> {
  int _step = 0; // 0=capture, 1=analyzing, 2=results
  Map<String, dynamic>? _analysisResult;

  // Analyze from camera or gallery
  Future<void> _captureAndAnalyze({ImageSource source = ImageSource.camera}) async {
    try {
      final picker = ImagePicker();
      final XFile? photo = await picker.pickImage(source: source, maxWidth: 800);
      if (photo == null) return;

      setState(() => _step = 1);

      final client = ref.read(apiClientProvider);
      final bytes = await photo.readAsBytes();

      FormData formData = FormData.fromMap({
        "file": MultipartFile.fromBytes(bytes, filename: photo.name),
      });

      final response = await client.post('/coach/market-lens-mock', data: formData);

      if (mounted) {
        setState(() {
          _analysisResult = response.data is Map
              ? Map<String, dynamic>.from(response.data as Map)
              : <String, dynamic>{};
          _step = 2;
        });
      }
    } catch (e) {
      debugPrint("MARKET LENS ERROR: $e");
      if (mounted) {
        setState(() => _step = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur caméra. Essayez depuis la galerie."))
        );
      }
    }
  }

  // Simulator / demo mode — returns mock data without camera
  Future<void> _simulateAnalysis() async {
    setState(() => _step = 1);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _analysisResult = {
          "name": "Poulet Rôti Monoprix",
          "score": 88,
          "kalicore": "B+",
          "pros": ["Riche en protéines (31g/100g)", "Faible en glucides", "Sans additifs artificiels"],
          "cons": ["Teneur en sel modérée"],
          "calories_100g": 165,
          "protein_100g": 31,
        };
        _step = 2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      appBar: AppBar(
        title: Text('Market Lens', style: GoogleFonts.outfit(
          color: KaliColors.text(mode), fontWeight: FontWeight.bold
        )),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: KaliColors.text(mode)),
      ),
      body: switch (_step) {
        1 => _AnalyzingView(mode: mode),
        2 => _ResultsView(
            mode: mode,
            result: _analysisResult,
            onRetry: () => setState(() => _step = 0),
          ),
        _ => _CaptureView(
            mode: mode,
            onCamera: () => _captureAndAnalyze(source: ImageSource.camera),
            onGallery: () => _captureAndAnalyze(source: ImageSource.gallery),
            onSimulate: _simulateAnalysis,
          ),
      },
    );
  }
}

// ── Capture View ─────────────────────────────────────────────────────────────
class _CaptureView extends StatelessWidget {
  final DualMode mode;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onSimulate;
  const _CaptureView({
    required this.mode,
    required this.onCamera,
    required this.onGallery,
    required this.onSimulate,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 32),
            // Scanner viewfinder illustration
            Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                color: KaliColors.surface(mode),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: KaliColors.primary(mode).withOpacity(0.6), width: 2),
                boxShadow: [BoxShadow(color: KaliColors.primary(mode).withOpacity(0.2), blurRadius: 32)],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.qr_code_scanner, size: 96, color: KaliColors.primary(mode).withOpacity(0.15)),
                  Positioned.fill(child: CustomPaint(painter: _CornerPainter(KaliColors.primary(mode)))),
                  Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.camera_alt, size: 40, color: KaliColors.primary(mode)),
                    const SizedBox(height: 12),
                    Text('Pointez vers le produit\nou son code-barres',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 14, color: KaliColors.textSecondary(mode))),
                  ]),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Camera button (primary)
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              onPressed: onCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Scanner avec la caméra'),
              style: ElevatedButton.styleFrom(
                backgroundColor: KaliColors.primary(mode),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )),

            const SizedBox(height: 12),

            // Gallery button (secondary)
            SizedBox(width: double.infinity, child: OutlinedButton.icon(
              onPressed: onGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choisir depuis la galerie'),
              style: OutlinedButton.styleFrom(
                foregroundColor: KaliColors.primary(mode),
                side: BorderSide(color: KaliColors.primary(mode).withOpacity(0.5)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )),

            const SizedBox(height: 12),

            // Demo mode
            SizedBox(width: double.infinity, child: TextButton.icon(
              onPressed: onSimulate,
              icon: Icon(Icons.science_outlined, color: KaliColors.textSecondary(mode)),
              label: Text('Mode démo (simulateur)',
                style: TextStyle(color: KaliColors.textSecondary(mode))),
            )),

            const SizedBox(height: 32),

            // Info banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: KaliColors.primary(mode).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KaliColors.primary(mode).withOpacity(0.2)),
              ),
              child: Row(children: [
                Icon(Icons.info_outline, color: KaliColors.primary(mode), size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(
                  'KALI analyse la qualité nutritionnelle et vous donne un score personnalisé basé sur votre objectif.',
                  style: GoogleFonts.outfit(color: KaliColors.textSecondary(mode), fontSize: 13),
                )),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Analyzing View ────────────────────────────────────────────────────────────
class _AnalyzingView extends StatelessWidget {
  final DualMode mode;
  const _AnalyzingView({required this.mode});

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 60, height: 60,
          child: CircularProgressIndicator(color: KaliColors.primary(mode), strokeWidth: 4)),
        const SizedBox(height: 32),
        Text('Analyse en cours...', style: GoogleFonts.outfit(
          fontSize: 22, fontWeight: FontWeight.bold, color: KaliColors.text(mode))),
        const SizedBox(height: 8),
        Text('KALI analyse la qualité du produit', style: TextStyle(color: KaliColors.textSecondary(mode))),
        const SizedBox(height: 4),
        Text('Cela prend quelques secondes', style: TextStyle(color: KaliColors.textSecondary(mode), fontSize: 12)),
      ],
    ));
  }
}

// ── Results View ──────────────────────────────────────────────────────────────
class _ResultsView extends StatelessWidget {
  final DualMode mode;
  final Map<String, dynamic>? result;
  final VoidCallback onRetry;
  const _ResultsView({required this.mode, required this.result, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (result == null) return Center(child: Text("Erreur", style: TextStyle(color: KaliColors.text(mode))));

    final name = result!['name'] ?? 'Produit Inconnu';
    final score = (result!['score'] ?? 0) as int;
    final kalicore = result!['kalicore'] ?? '?';
    final pros = List<String>.from(result!['pros'] ?? []);
    final cons = List<String>.from(result!['cons'] ?? []);
    final cal = result!['calories_100g'] ?? 0;
    final prot = result!['protein_100g'] ?? 0;

    final Color scoreColor;
    final String scoreLabel;
    if (score >= 80) {
      scoreColor = const Color(0xFF4CAF50);
      scoreLabel = 'Excellent choix !';
    } else if (score >= 60) {
      scoreColor = Colors.orange;
      scoreLabel = 'Choix correct';
    } else {
      scoreColor = Colors.red;
      scoreLabel = 'À éviter';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score header card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: KaliColors.surface(mode),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scoreColor.withOpacity(0.4)),
              boxShadow: [BoxShadow(color: scoreColor.withOpacity(0.1), blurRadius: 20)],
            ),
            child: Row(children: [
              // Score circle
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scoreColor.withOpacity(0.15),
                  border: Border.all(color: scoreColor, width: 3),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$score', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: scoreColor)),
                  Text('/100', style: TextStyle(fontSize: 10, color: scoreColor)),
                ]),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: KaliColors.text(mode))),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: scoreColor.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text('KALI$kalicore — $scoreLabel', style: TextStyle(fontSize: 12, color: scoreColor, fontWeight: FontWeight.w600)),
                ),
              ])),
            ]),
          ),

          const SizedBox(height: 20),

          // Macros
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KaliColors.surface(mode),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KaliColors.border),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _MacroItem('Calories', '$cal kcal', Icons.local_fire_department, Colors.orange, mode),
              Container(width: 1, height: 40, color: KaliColors.border),
              _MacroItem('Protéines', '${prot}g', Icons.fitness_center, Colors.blue, mode),
            ]),
          ),

          const SizedBox(height: 20),

          // Pros
          if (pros.isNotEmpty) ...[
            Text("✅ Points Forts", style: GoogleFonts.outfit(color: KaliColors.text(mode), fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...pros.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Icon(Icons.check_circle, color: const Color(0xFF4CAF50), size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(p, style: TextStyle(color: KaliColors.text(mode)))),
              ]),
            )),
            const SizedBox(height: 16),
          ],

          // Cons
          if (cons.isNotEmpty) ...[
            Text("⚠️ Points Faibles", style: GoogleFonts.outfit(color: KaliColors.text(mode), fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...cons.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                const Icon(Icons.cancel, color: Colors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(c, style: TextStyle(color: KaliColors.text(mode)))),
              ]),
            )),
            const SizedBox(height: 16),
          ],

          const SizedBox(height: 32),

          // Retry button
          SizedBox(width: double.infinity, child: OutlinedButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.qr_code_scanner, color: KaliColors.primary(mode)),
            label: Text('Scanner un autre produit', style: TextStyle(color: KaliColors.primary(mode))),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: KaliColors.primary(mode).withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          )),
        ],
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final DualMode mode;
  const _MacroItem(this.label, this.value, this.icon, this.color, this.mode);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: KaliColors.text(mode))),
      Text(label, style: TextStyle(fontSize: 12, color: KaliColors.textSecondary(mode))),
    ]);
  }
}

// Corner brackets for the scanner viewfinder
class _CornerPainter extends CustomPainter {
  final Color color;
  _CornerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 24.0;
    const pad = 12.0;

    // Top-left
    canvas.drawLine(Offset(pad, pad + len), Offset(pad, pad), paint);
    canvas.drawLine(Offset(pad, pad), Offset(pad + len, pad), paint);
    // Top-right
    canvas.drawLine(Offset(size.width - pad - len, pad), Offset(size.width - pad, pad), paint);
    canvas.drawLine(Offset(size.width - pad, pad), Offset(size.width - pad, pad + len), paint);
    // Bottom-left
    canvas.drawLine(Offset(pad, size.height - pad - len), Offset(pad, size.height - pad), paint);
    canvas.drawLine(Offset(pad, size.height - pad), Offset(pad + len, size.height - pad), paint);
    // Bottom-right
    canvas.drawLine(Offset(size.width - pad - len, size.height - pad), Offset(size.width - pad, size.height - pad), paint);
    canvas.drawLine(Offset(size.width - pad, size.height - pad - len), Offset(size.width - pad, size.height - pad), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
