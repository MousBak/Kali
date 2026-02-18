// KALI — Market Lens Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';

class MarketLensScreen extends ConsumerStatefulWidget {
  const MarketLensScreen({super.key});
  @override
  ConsumerState<MarketLensScreen> createState() => _MarketLensScreenState();
}

class _MarketLensScreenState extends ConsumerState<MarketLensScreen> {
  int _step = 0; // 0=capture, 1=analyzing, 2=results

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Market Lens')),
      body: _step == 0
          ? _CaptureView(mode: mode, onCapture: () => setState(() => _step = 1))
          : _step == 1
              ? _AnalyzingView(mode: mode, onDone: () => setState(() => _step = 2))
              : _ResultsView(mode: mode, onRetry: () => setState(() => _step = 0)),
    );
  }
}

class _CaptureView extends StatelessWidget {
  final DualMode mode;
  final VoidCallback onCapture;
  const _CaptureView({required this.mode, required this.onCapture});

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 250, height: 250,
          decoration: BoxDecoration(
            color: KaliColors.card(mode),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: KaliColors.primary(mode).withOpacity(0.3), width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.camera_alt, size: 64, color: KaliColors.primary(mode)),
              const SizedBox(height: 12),
              Text('Pointez vers\nvotre plat', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: KaliColors.textSecondary(mode))),
            ],
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: onCapture,
          icon: const Icon(Icons.camera),
          label: const Text('Prendre la photo'),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: () {}, child: const Text('Choisir depuis la galerie')),
      ],
    ));
  }
}

class _AnalyzingView extends StatefulWidget {
  final DualMode mode;
  final VoidCallback onDone;
  const _AnalyzingView({required this.mode, required this.onDone});
  @override
  State<_AnalyzingView> createState() => _AnalyzingViewState();
}

class _AnalyzingViewState extends State<_AnalyzingView> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), widget.onDone);
  }

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 60, height: 60, child: CircularProgressIndicator(
          color: KaliColors.primary(widget.mode), strokeWidth: 4,
        )),
        const SizedBox(height: 24),
        const Text('Analyse en cours...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('KALI identifie vos aliments', style: TextStyle(color: KaliColors.textSecondary(widget.mode))),
      ],
    ));
  }
}

class _ResultsView extends StatelessWidget {
  final DualMode mode;
  final VoidCallback onRetry;
  const _ResultsView({required this.mode, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Confidence badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.verified, color: Colors.green, size: 16),
              SizedBox(width: 4),
              Text('Confiance élevée', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 16),
          // Total
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: KaliColors.gradient(mode),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [
                  Text('507', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                  Text('kcal', style: TextStyle(color: Colors.white70)),
                ]),
                Column(children: [
                  Text('49g', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                  Text('Prot', style: TextStyle(color: Colors.white70)),
                ]),
                Column(children: [
                  Text('56g', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                  Text('Gluc', style: TextStyle(color: Colors.white70)),
                ]),
                Column(children: [
                  Text('8g', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                  Text('Lip', style: TextStyle(color: Colors.white70)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Aliments détectés', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _DetectedItemTile(label: 'Blanc de poulet', portion: '150g', cal: 248, confidence: 'high', mode: mode),
          _DetectedItemTile(label: 'Riz blanc', portion: '200g', cal: 260, confidence: 'high', mode: mode),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: onRetry, child: const Text('Reprendre'))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('Ajouter au journal'))),
          ]),
        ],
      ),
    );
  }
}

class _DetectedItemTile extends StatelessWidget {
  final String label, portion, confidence;
  final int cal;
  final DualMode mode;
  const _DetectedItemTile({required this.label, required this.portion, required this.cal, required this.confidence, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(portion, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
        ])),
        Text('$cal kcal', style: TextStyle(fontWeight: FontWeight.w600, color: KaliColors.primary(mode))),
        const SizedBox(width: 8),
        const Icon(Icons.edit, size: 18, color: Colors.grey),
      ]),
    );
  }
}
