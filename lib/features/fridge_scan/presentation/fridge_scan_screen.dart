// KALI — Fridge Anti-gaspi Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';

class FridgeScanScreen extends ConsumerStatefulWidget {
  const FridgeScanScreen({super.key});

  @override
  ConsumerState<FridgeScanScreen> createState() => _FridgeScanScreenState();
}

class _FridgeScanScreenState extends ConsumerState<FridgeScanScreen> {
  bool _isLoading = false;
  List<String> _detectedIngredients = [];
  bool _scanComplete = false;

  Future<void> _scanFridge() async {
    try {
      final picker = ImagePicker();
      XFile? photo;
      try {
        // Try camera first
        photo = await picker.pickImage(source: ImageSource.camera, maxWidth: 800);
      } catch (e) {
        debugPrint("Camera failed ($e), trying gallery...");
        // Fallback to gallery if camera is not available (e.g. simulator/desktop)
        photo = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
      }
      
      if (photo == null) return;

      setState(() { _isLoading = true; _scanComplete = false; });

      final client = ref.read(apiClientProvider);
      
      // Read bytes for universal support (Web + Mobile)
      final bytes = await photo.readAsBytes();
      final fileName = photo.name;
      
      FormData formData = FormData.fromMap({
        "file": MultipartFile.fromBytes(bytes, filename: fileName.isNotEmpty ? fileName : "upload.jpg"),
      });

      final response = await client.post('/coach/vision', data: formData);

      if (mounted) {
        final respData = response.data is Map
            ? Map<String, dynamic>.from(response.data as Map)
            : <String, dynamic>{};
        final detected = List<String>.from(respData['detected_ingredients'] ?? []);
        setState(() {
          _detectedIngredients = detected;
          _isLoading = false;
          _scanComplete = true;
        });
      }
    } catch (e) {
      debugPrint("FRIDGE SCAN ERROR: $e");
      if (mounted) {
        setState(() { _isLoading = false; });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur analyse: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Frigo Anti-gaspi'),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: KaliColors.surface(mode), // Consistent surface color
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KaliColors.border),
              ),
              child: Column(children: [
                Icon(_scanComplete ? Icons.check_circle : Icons.kitchen, size: 48, color: _scanComplete ? Colors.green : KaliColors.primary(mode)),
                const SizedBox(height: 12),
                Text(_scanComplete ? 'Analyse terminée !' : 'Photographiez votre frigo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: KaliColors.text(mode))),
                const SizedBox(height: 4),
                if (!_scanComplete)
                  Text('KALI détectera les aliments et vous proposera\ndes recettes anti-gaspi',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: KaliColors.textSecondary(mode))),
                const SizedBox(height: 16),
                
                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  ElevatedButton.icon(
                    onPressed: _scanFridge,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(_scanComplete ? 'Re-scanner' : 'Scanner le frigo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KaliColors.primary(mode),
                      foregroundColor: Colors.white,
                    ),
                  ),
              ]),
            ),
            
            if (_scanComplete && _detectedIngredients.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text('🥗 Aliments détectés', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _detectedIngredients.map((i) => Chip(
                  label: Text(i),
                  backgroundColor: KaliColors.primary(mode).withOpacity(0.1),
                  labelStyle: TextStyle(color: KaliColors.primary(mode)),
                  side: BorderSide.none,
                )).toList(),
              ),
            ],

            const SizedBox(height: 24),
            const Text('💰 Économies estimées', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: KaliColors.gradient(mode),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                const Text('~15€', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
                const SizedBox(width: 12),
                const Expanded(child: Text('d\'économies potentielles\ncette semaine',
                  style: TextStyle(color: Colors.white70))),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
