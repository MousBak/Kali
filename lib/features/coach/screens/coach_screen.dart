// KALI — Coach Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/kali_theme.dart';
// import '../../../core/config/app_router.dart';
import '../../journal/providers/meal_providers.dart'; // Pour apiClientProvider

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});
  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final _ingredientController = TextEditingController();
  final List<String> _ingredients = [];
  List<dynamic> _recipes = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Cooking Coach')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mode == DualMode.light ? '🥗 Recettes satiété' : '💪 Recettes performance',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Dites-moi vos ingrédients, je crée vos recettes.',
              style: TextStyle(color: KaliColors.textSecondary(mode))),
            const SizedBox(height: 20),
            // Input
            Row(children: [
              Expanded(child: TextField(
                controller: _ingredientController,
                decoration: const InputDecoration(hintText: 'Ex: poulet, riz, brocoli...'),
                onSubmitted: (v) => _addIngredient(v),
              )),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _addIngredient(_ingredientController.text),
                icon: Icon(Icons.add_circle, color: KaliColors.primary(mode), size: 36),
              ),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: _ingredients.map((i) => Chip(
              label: Text(i),
              onDeleted: () => setState(() => _ingredients.remove(i)),
              backgroundColor: KaliColors.primary(mode).withOpacity(0.1),
            )).toList()),
            const SizedBox(height: 20),
            
            if (_ingredients.isNotEmpty)
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: _isLoading ? null : _generateRecipes,
                child: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                    : const Text('Générer des recettes'),
              )),
            
            const SizedBox(height: 20),
            
            if (_recipes.isNotEmpty) ..._recipes.map((r) => Column(
                children: [
                    _RecipeCard(
                        title: r['title'], 
                        time: '${r['prep_time_min'] ?? 20} min', 
                        diff: r['difficulty'] ?? 'Moyen', 
                        cal: (r['total_calories'] ?? 0).round(), 
                        mode: mode
                    ),
                    const SizedBox(height: 12),
                ],
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _addIngredient(String val) {
    if (val.trim().isNotEmpty && !_ingredients.contains(val.trim())) {
      setState(() {
        _ingredients.add(val.trim());
        _ingredientController.clear();
      });
    }
  }

  Future<void> _generateRecipes() async {
    setState(() => _isLoading = true);
    try {
        final client = ref.read(apiClientProvider);
        final mode = ref.read(dualModeProvider);
        final results = await client.getRecipes(_ingredients, mode == DualMode.light ? 'light' : 'dark');
        setState(() => _recipes = results);
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
        setState(() => _isLoading = false);
    }
  }
}

class _RecipeCard extends StatelessWidget {
  final String title, time, diff;
  final int cal;
  final DualMode mode;
  const _RecipeCard({required this.title, required this.time, required this.diff, required this.cal, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.timer, size: 16, color: KaliColors.textSecondary(mode)),
          const SizedBox(width: 4),
          Text(time, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
          const SizedBox(width: 16),
          Icon(Icons.restaurant, size: 16, color: KaliColors.textSecondary(mode)),
          const SizedBox(width: 4),
          Text(diff, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
          const Spacer(),
          Text('$cal kcal', style: TextStyle(fontWeight: FontWeight.w700, color: KaliColors.primary(mode))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Voir recette'))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('Sauvegarder'))),
        ]),
      ]),
    );
  }
}
