import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_buttons.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:kali_app/widgets/confidence_badge.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum MarketLensState { initial, scanning, results, editing }

class MarketLensScreen extends ConsumerStatefulWidget {
  const MarketLensScreen({super.key});

  @override
  ConsumerState<MarketLensScreen> createState() => _MarketLensScreenState();
}

class _MarketLensScreenState extends ConsumerState<MarketLensScreen> {
  MarketLensState _state = MarketLensState.initial;

  void _scanProduct() async {
    setState(() => _state = MarketLensState.scanning);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _state = MarketLensState.results);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(title: Text(l10n.marketLensTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_state == MarketLensState.scanning) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.marketLensScanning),
          ],
        ),
      );
    } else if (_state == MarketLensState.results) {
      return _buildResults(l10n);
    }

    // Initial state (Camera Mock)
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: Colors.black26, child: const Center(child: Text("Camera Preview", style: TextStyle(color: Colors.white)))),
        Positioned(
          bottom: 40,
          left: 20,
          right: 20,
          child: KaliPrimaryButton(
            text: "Capture",
            onPressed: _scanProduct,
          ),
        ),
      ],
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.marketLensResults, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.m),
          
          KaliCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Greek Yogurt", style: Theme.of(context).textTheme.titleLarge),
                    const ConfidenceBadge(level: ConfidenceLevel.high),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                const Divider(),
                const SizedBox(height: AppSpacing.s),
                _MacroRow("Calories", "120"),
                _MacroRow("Protein", "15g"),
                _MacroRow("Carbs", "8g"),
                _MacroRow("Fat", "0g"),
              ],
            ),
          ),
          
          const SizedBox(height: AppSpacing.l),
          KaliPrimaryButton(
            text: l10n.marketLensAddToLog,
            onPressed: () {
               // Add to log logic
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Added to log!")));
               Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  final String label;
  final String value;

  const _MacroRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
