// ========================
// KALI — Add Meal Screen (Journal rapide <10s)
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';
import '../providers/meal_providers.dart';
import '../../home/providers/dashboard_providers.dart'; // Pour refresh dashboard après ajout

class AddMealScreen extends ConsumerStatefulWidget {
  const AddMealScreen({super.key});

  @override
  ConsumerState<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends ConsumerState<AddMealScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _selectedSlot = 'breakfast';
  String _searchQuery = ''; // État pour la recherche

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Ajouter un repas'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Slot selector
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _slotChip('breakfast', '☀️ Petit-déj', mode),
                    _slotChip('lunch', '🍽️ Déjeuner', mode),
                    _slotChip('dinner', '🌙 Dîner', mode),
                    _slotChip('snack', '🍫 Snack', mode),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Tab bar
              TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: KaliColors.primary(mode),
                labelColor: KaliColors.primary(mode),
                tabs: const [
                  Tab(text: '🔍 Recherche'),
                  Tab(text: '🕐 Récents'),
                  Tab(text: '⭐ Favoris'),
                  Tab(text: '📷 Barcode'),
                  Tab(text: '🤳 Photo'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SearchTab(
            mode: mode,
            searchQuery: _searchQuery,
            onSearchChanged: (val) => setState(() => _searchQuery = val),
            slot: _selectedSlot,
            onAdd: (food) => _logMeal(food),
          ),
          _RecentsTab(
             mode: mode,
             slot: _selectedSlot,
             onAdd: (food) => _logMeal(food),
          ),
          _FavoritesTab(
             mode: mode,
             slot: _selectedSlot,
             onAdd: (food) => _logMeal(food),
          ),
          _BarcodeTab(mode: mode, slot: _selectedSlot),
          _PhotoTab(mode: mode, slot: _selectedSlot),
        ],
      ),
    );
  }

  Future<void> _logMeal(Map<String, dynamic> food) async {
      final controller = ref.read(logMealControllerProvider.notifier);
      // Logique simplifiée sans modal de quantité pour la demo (ajoute portion par défaut)
      // Idéalement ouvrir une modal pour choisir la quantité
      try {
        await controller.logMeal(
          date: DateTime.now(),
          mealSlot: _selectedSlot,
          foodLabel: food['label_fr'] ?? food['label_en'] ?? food['food_label'],
          portionG: (food['typical_portions'] != null && (food['typical_portions'] as List).isNotEmpty)
             ? (food['typical_portions'][0]['grams'] as num).toDouble()
             : 100.0,
          calories: (food['calories_per_100g'] ?? food['calories'] ?? 0).toDouble(), // Simplification
          protein: (food['protein_per_100g'] ?? food['protein_g'] ?? 0).toDouble(),
          carbs: (food['carbs_per_100g'] ?? food['carbs_g'] ?? 0).toDouble(),
          fat: (food['fat_per_100g'] ?? food['fat_g'] ?? 0).toDouble(),
          foodRefId: food['id'] ?? food['food_ref_id'],
        );
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Repas ajouté !')));
           // Refresh dashboard explicitly si besoin, mais provider invalide déjà
           // context.pop(); // Rester sur l'écran pour ajouter autre chose ? Ou fermer ?
        }
      } catch(e) {
         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
  }
    final selected = _selectedSlot == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSlot = value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? KaliColors.primary(mode).withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? KaliColors.primary(mode) : Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Center(child: Text(label, style: TextStyle(
            fontSize: 11, fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? KaliColors.primary(mode) : null,
          ))),
        ),
      ),
    );
  }
}

// ── Search Tab ──
class _SearchTab extends ConsumerWidget {
  final DualMode mode;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final String slot;
  final Function(Map<String, dynamic>) onAdd;

  const _SearchTab({
    required this.mode,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.slot,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchAsync = ref.watch(foodSearchProvider(searchQuery));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: onSearchChanged,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Chercher un aliment (ex: pomme)...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onSearchChanged(''))
                  : null,
            ),
          ),
        ),
        Expanded(
          child: searchQuery.isEmpty
              ? Center(child: Text('Tapez pour chercher', style: TextStyle(color: KaliColors.textSecondary(mode))))
              : searchAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Erreur: $err')),
                  data: (results) {
                    if (results.isEmpty) return const Center(child: Text('Aucun résultat'));
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: results.length,
                      itemBuilder: (context, index) => _FoodListTile(
                          mode: mode,
                          food: results[index],
                          onAdd: () => onAdd(results[index]),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FoodListTile extends StatelessWidget {
  final DualMode mode;
  final Map<String, dynamic> food;
  final VoidCallback onAdd;

  const _FoodListTile({required this.mode, required this.food, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final label = food['label_fr'] ?? food['label_en'] ?? food['food_label'] ?? 'Inconnu';
    final cal = food['calories_per_100g'] ?? food['calories'] ?? 0;
    final prot = food['protein_per_100g'] ?? food['protein_g'] ?? 0;
    
    // Gérer l'affichage portion
    String portionText = '100g';
    if (food['typical_portions'] != null && (food['typical_portions'] as List).isNotEmpty) {
        portionText = food['typical_portions'][0]['label'];
    } else if (food['portion_g'] != null) {
        portionText = '${food['portion_g']}g';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: KaliColors.text(mode))),
              Text('$cal kcal / $portionText • P:$prot', style: TextStyle(fontSize: 12, color: KaliColors.textSecondary(mode))),
            ],
          )),
          // Portion rapide bouton
          InkWell(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: KaliColors.primary(mode).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                   Text(portionText, style: TextStyle(fontSize: 12, color: KaliColors.primary(mode), fontWeight: FontWeight.w600)),
                   const SizedBox(width: 4),
                   Icon(Icons.add_circle, size: 16, color: KaliColors.primary(mode)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Recents Tab ──
class _RecentsTab extends ConsumerWidget {
  final DualMode mode;
  final String slot;
  final Function(Map<String, dynamic>) onAdd;
  const _RecentsTab({required this.mode, required this.slot, required this.onAdd});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentsAsync = ref.watch(recentFoodsProvider);
    
    return recentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
        data: (recents) {
            if (recents.isEmpty) return Center(child: Text('Aucun historique', style: TextStyle(color: KaliColors.textSecondary(mode))));
            return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: recents.length,
                itemBuilder: (ctx, i) => _FoodListTile(mode: mode, food: recents[i], onAdd: () => onAdd(recents[i])),
            );
        },
    );
  }
}

// ── Favorites Tab ──
class _FavoritesTab extends ConsumerWidget {
  final DualMode mode;
  final String slot;
  final Function(Map<String, dynamic>) onAdd;
  const _FavoritesTab({required this.mode, required this.slot, required this.onAdd});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
      final favsAsync = ref.watch(favoriteFoodsProvider);
      return favsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
        data: (favs) {
            if (favs.isEmpty) return Center(child: Text('Aucun favori', style: TextStyle(color: KaliColors.textSecondary(mode))));
            return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favs.length,
                itemBuilder: (ctx, i) => _FoodListTile(mode: mode, food: favs[i], onAdd: () => onAdd(favs[i])),
            );
        },
    );
  }
}

// ── Barcode Tab ──
class _BarcodeTab extends StatelessWidget {
  final DualMode mode;
  final String slot;
  const _BarcodeTab({required this.mode, required this.slot});

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 200, height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: KaliColors.primary(mode), width: 2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(Icons.qr_code_scanner, size: 80, color: KaliColors.primary(mode)),
        ),
        const SizedBox(height: 16),
        Text('Scanner un code-barres', style: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
        )),
        const SizedBox(height: 4),
        Text('Gratuit et illimité', style: TextStyle(color: KaliColors.textSecondary(mode))),
      ],
    ));
  }
}

// ── Photo Tab ──
class _PhotoTab extends StatelessWidget {
  final DualMode mode;
  final String slot;
  const _PhotoTab({required this.mode, required this.slot});

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
            gradient: KaliColors.gradient(mode),
            borderRadius: BorderRadius.circular(60),
          ),
          child: const Icon(Icons.camera_alt, size: 48, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text('Market Lens', style: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700, color: KaliColors.text(mode),
        )),
        const SizedBox(height: 4),
        Text('Prenez en photo votre plat\npour obtenir les macros instantanément',
          textAlign: TextAlign.center,
          style: TextStyle(color: KaliColors.textSecondary(mode)),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => context.go('/market-lens'),
          icon: const Icon(Icons.camera_alt),
          label: const Text('Ouvrir la caméra'),
        ),
      ],
    ));
  }
}
