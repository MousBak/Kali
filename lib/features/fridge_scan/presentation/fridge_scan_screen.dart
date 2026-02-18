import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_buttons.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// Simple state enum
enum FridgeScanState { initial, scanning, results }

class FridgeScanScreen extends ConsumerStatefulWidget {
  const FridgeScanScreen({super.key});

  @override
  ConsumerState<FridgeScanScreen> createState() => _FridgeScanScreenState();
}

class _FridgeScanScreenState extends ConsumerState<FridgeScanScreen> {
  FridgeScanState _state = FridgeScanState.initial;

  void _startScan() async {
    setState(() => _state = FridgeScanState.scanning);
    // Mock processing delay
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _state = FridgeScanState.results);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(title: Text(l10n.fridgeScanTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    switch (_state) {
      case FridgeScanState.initial:
        return _buildInitialState(l10n);
      case FridgeScanState.scanning:
        return const Center(child: CircularProgressIndicator());
      case FridgeScanState.results:
        return _buildResultsState(l10n);
    }
  }

  Widget _buildInitialState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.kitchen, size: 100, color: Colors.grey),
            const SizedBox(height: AppSpacing.m),
            Text(l10n.fridgeScanSubtitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xl),
            KaliPrimaryButton(
              text: l10n.fridgeScanButton,
              onPressed: _startScan,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsState(AppLocalizations l10n) {
    // Mock data
    final inventory = ["Eggs", "Milk", "Spinach", "Chicken Breast", "Yogurt", "Tomatoes"];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.fridgeScanResults, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.m),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: inventory.map((item) => Chip(
              label: Text(item),
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
            )).toList(),
          ),
          const SizedBox(height: AppSpacing.l),
          Text("Suggested Recipes", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.s),
          const KaliCard(
            child: ListTile(
              title: Text("Spinach & Chicken Omelet"),
              subtitle: Text("Uses: Eggs, Spinach, Chicken"),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 8),
          const KaliCard(
            child: ListTile(
              title: Text("Tomato & Yogurt Salad"),
              subtitle: Text("Uses: Tomatoes, Yogurt"),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}
