// ========================
// KALI — Add Meal Screen (Journal rapide <10s)
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/core/router/app_router.dart';
import 'package:kali_app/features/journal/providers/meal_providers.dart';
import 'package:kali_app/features/journal/data/food_repository.dart';
import 'package:kali_app/features/home/providers/dashboard_providers.dart'; // Pour refresh dashboard après ajout

import 'package:kali_app/l10n/app_localizations.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AddMealScreen extends ConsumerStatefulWidget {
  final String? initialSlot;
  const AddMealScreen({super.key, this.initialSlot});

  @override
  ConsumerState<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends ConsumerState<AddMealScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  late String _selectedSlot;
  String _searchQuery = ''; // État pour la recherche

  @override
  void initState() {
    super.initState();
    _selectedSlot = widget.initialSlot ?? 'breakfast';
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
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.addMealTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Slot selector
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _slotChip('breakfast', '☀️ ${l10n.mealBreakfast}', mode),
                    _slotChip('lunch', '🍽️ ${l10n.mealLunch}', mode),
                    _slotChip('dinner', '🌙 ${l10n.mealDinner}', mode),
                    _slotChip('snack', '🍫 ${l10n.mealSnack}', mode),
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
                tabs: [
                  Tab(text: '🔍 ${l10n.addMealTabSearch}'),
                  Tab(text: '🕐 ${l10n.addMealTabRecent}'),
                  Tab(text: '⭐ ${l10n.addMealTabFavorite}'),
                  Tab(text: '📷 ${l10n.addMealTabBarcode}'),
                  Tab(text: '🤳 ${l10n.addMealTabPhoto}'),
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
      final l10n = AppLocalizations.of(context)!;
      // Logique simplifiée sans modal de quantité pour la demo (ajoute portion par défaut)
      // Idéalement ouvrir une modal pour choisir la quantité
      try {
        await controller.logMeal(
          date: DateTime.now(),
          mealSlot: _selectedSlot,
          foodLabel: food['name'] ?? food['label_fr'] ?? food['label_en'] ?? food['food_label'] ?? 'Repas',
          portionG: (food['typical_portions'] != null && (food['typical_portions'] as List).isNotEmpty)
             ? (food['typical_portions'][0]['grams'] as num).toDouble()
             : 100.0,
          calories: (food['calories_per_100g'] ?? food['calories'] ?? 0).toDouble(), 
          protein: (food['protein_per_100g'] ?? food['protein'] ?? food['protein_g'] ?? 0).toDouble(),
          carbs: (food['carbs_per_100g'] ?? food['carbs'] ?? food['carbs_g'] ?? 0).toDouble(),
          fat: (food['fat_per_100g'] ?? food['fat'] ?? food['fat_g'] ?? 0).toDouble(),
          foodRefId: food['id'] ?? food['food_ref_id'],
        );
        
        ref.invalidate(dashboardProvider);    // Refresh home dashboard
        ref.invalidate(recentFoodsProvider);  // Refresh recents tab
        
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.addMealAdded)));
        }
      } catch(e) {
         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
  }

  Widget _slotChip(String value, String label, DualMode mode) {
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
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: onSearchChanged,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.addMealSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onSearchChanged(''))
                  : null,
            ),
          ),
        ),
        Expanded(
          child: searchQuery.isEmpty
              ? Center(child: Text(l10n.addMealTypeSearch, style: TextStyle(color: KaliColors.textSecondary(mode))))
              : searchAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Erreur: $err')),
                  data: (results) {
                    if (results.isEmpty) return Center(child: Text(l10n.addMealNoResult));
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

class _FoodListTile extends ConsumerStatefulWidget {
  final DualMode mode;
  final Map<String, dynamic> food;
  final VoidCallback onAdd;
  final bool showFavStar;

  const _FoodListTile({
    required this.mode,
    required this.food,
    required this.onAdd,
    this.showFavStar = true,
  });

  @override
  ConsumerState<_FoodListTile> createState() => _FoodListTileState();
}

class _FoodListTileState extends ConsumerState<_FoodListTile> {
  bool _starred = false;
  bool _starLoading = false;

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final mode = widget.mode;

    final label = food['name'] ?? food['label_fr'] ?? food['label_en'] ?? food['food_label'] ?? 'Inconnu';
    final brand = food['brand'] ?? food['brands'] ?? '';
    final cal = food['calories_per_100g'] ?? food['calories'] ?? 0;
    final prot = food['protein_per_100g'] ?? food['protein'] ?? food['protein_g'] ?? 0;
    final carbs = food['carbs_per_100g'] ?? food['carbs'] ?? food['carbs_g'] ?? 0;
    final fat = food['fat_per_100g'] ?? food['fat'] ?? food['fat_g'] ?? 0;

    String portionText = '100g';
    if (food['typical_portions'] != null && (food['typical_portions'] as List).isNotEmpty) {
      portionText = food['typical_portions'][0]['label'];
    } else if (food['portion_display'] != null) {
      portionText = food['portion_display'];
    } else if (food['portion_g'] != null) {
      portionText = '${food['portion_g']}g';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KaliColors.card(mode),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KaliColors.border.withOpacity(0.5)),
      ),
      child: Row(children: [
        // Calorie badge
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: KaliColors.primary(mode).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${(cal as num).round()}', style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: KaliColors.primary(mode),
            )),
            Text('kcal', style: TextStyle(fontSize: 9, color: KaliColors.primary(mode).withOpacity(0.7))),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(
            fontWeight: FontWeight.w600, color: KaliColors.text(mode), fontSize: 14,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(
            brand.isNotEmpty
              ? '$brand • P:${(prot as num).round()}g G:${(carbs as num).round()}g L:${(fat as num).round()}g'
              : 'P:${(prot as num).round()}g G:${(carbs as num).round()}g L:${(fat as num).round()}g',
            style: TextStyle(fontSize: 11, color: KaliColors.textSecondary(mode)),
          ),
        ])),
        // ⭐ Star toggle
        if (widget.showFavStar)
          GestureDetector(
            onTap: _starLoading ? null : () async {
              setState(() => _starLoading = true);
              final repo = ref.read(foodRepositoryProvider);
              final result = await repo.toggleFavorite(food);
              if (mounted) {
                setState(() {
                  _starred = !_starred;
                  _starLoading = false;
                });
                ref.invalidate(favoriteFoodsProvider);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(_starred ? '⭐ Ajouté aux favoris' : 'Retiré des favoris'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ));
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _starLoading
                ? SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: KaliColors.primary(mode)),
                  )
                : Icon(
                    _starred ? Icons.star_rounded : Icons.star_border_rounded,
                    color: _starred ? const Color(0xFFFFD700) : KaliColors.textSecondary(mode),
                    size: 22,
                  ),
            ),
          ),
        // ➕ Add button
        GestureDetector(
          onTap: widget.onAdd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: KaliColors.primary(mode),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(portionText, style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(width: 4),
              const Icon(Icons.add, size: 14, color: Colors.white),
            ]),
          ),
        ),
      ]),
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
      error: (err, stack) => _EmptyState(
        icon: '🕐',
        title: 'Historique indisponible',
        subtitle: 'Connectez-vous pour voir vos repas récents',
        mode: mode,
      ),
      data: (recents) {
        if (recents.isEmpty) return _EmptyState(
          icon: '🕐',
          title: 'Aucun repas récent',
          subtitle: 'Les aliments que vous ajoutez apparaîtront ici',
          mode: mode,
        );
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: recents.length,
          itemBuilder: (ctx, i) => _FoodListTile(
            mode: mode,
            food: recents[i],
            onAdd: () => onAdd(recents[i]),
            showFavStar: true,
          ),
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
      error: (err, stack) => _EmptyState(
        icon: '⭐',
        title: 'Favoris indisponibles',
        subtitle: 'Connectez-vous pour accéder à vos favoris',
        mode: mode,
      ),
      data: (favs) {
        if (favs.isEmpty) return _EmptyState(
          icon: '⭐',
          title: 'Aucun favori',
          subtitle: 'Appuyez sur ⭐ sur un aliment pour l\'ajouter ici',
          mode: mode,
        );
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favs.length,
          itemBuilder: (ctx, i) => Dismissible(
            key: Key(favs[i]['id']?.toString() ?? i.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            onDismissed: (_) async {
              final repo = ref.read(foodRepositoryProvider);
              await repo.toggleFavorite(favs[i]);
              ref.invalidate(favoriteFoodsProvider);
            },
            child: _FoodListTile(
              mode: mode,
              food: favs[i],
              onAdd: () => onAdd(favs[i]),
              showFavStar: false, // Already a fav, no need for star
            ),
          ),
        );
      },
    );
  }
}

// ── Empty State ──
class _EmptyState extends StatelessWidget {
  final String icon, title, subtitle;
  final DualMode mode;
  const _EmptyState({required this.icon, required this.title, required this.subtitle, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(icon, style: const TextStyle(fontSize: 56)),
        const SizedBox(height: 16),
        Text(title, style: TextStyle(
          fontSize: 17, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
        ), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(subtitle, style: TextStyle(
          fontSize: 13, color: KaliColors.textSecondary(mode),
        ), textAlign: TextAlign.center),
      ]),
    ));
  }
}




// ── Barcode Tab ──
class _BarcodeTab extends StatefulWidget {
  final DualMode mode;
  final String slot;
  const _BarcodeTab({required this.mode, required this.slot});

  @override
  State<_BarcodeTab> createState() => _BarcodeTabState();
}

class _BarcodeTabState extends State<_BarcodeTab> {
  final MobileScannerController controller = MobileScannerController();
  final TextEditingController _manualController = TextEditingController();
  bool _isProcessing = false;
  bool _cameraError = false;

  @override
  void dispose() {
    controller.dispose();
    _manualController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null) {
        _isProcessing = true;
        _handleBarcode(barcode.rawValue!);
        break;
      }
    }
  }

  void _handleBarcode(String code) {
    controller.stop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _BarcodeResultModal(code: code, mode: widget.mode, slot: widget.slot),
    ).then((_) {
      if (mounted) {
        _isProcessing = false;
        controller.start();
      }
    });
  }

  void _submitManual() {
    final code = _manualController.text.trim();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    _handleBarcode(code);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Manual entry (always visible) ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _manualController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: KaliColors.text(widget.mode)),
              decoration: InputDecoration(
                hintText: 'Code-barres (ex: 3017620422003)',
                hintStyle: TextStyle(color: KaliColors.textSecondary(widget.mode).withOpacity(0.5), fontSize: 13),
                filled: true,
                fillColor: KaliColors.surface(widget.mode),
                prefixIcon: Icon(Icons.qr_code, color: KaliColors.primary(widget.mode)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              ),
              onSubmitted: (_) => _submitManual(),
            )),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _submitManual,
              style: ElevatedButton.styleFrom(
                backgroundColor: KaliColors.primary(widget.mode),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Rechercher'),
            ),
          ]),
        ),

        // Demo quick-test button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            Icon(Icons.science_outlined, size: 14, color: KaliColors.textSecondary(widget.mode)),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _handleBarcode('3017620422003'), // Nutella for demo
              child: Text('Démo: scanner Nutella',
                style: TextStyle(fontSize: 12, color: KaliColors.primary(widget.mode),
                  decoration: TextDecoration.underline)),
            ),
          ]),
        ),

        const Divider(height: 16),

        // ── Camera scanner ──
        Expanded(
          child: _cameraError
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.videocam_off, size: 48, color: KaliColors.textSecondary(widget.mode)),
                const SizedBox(height: 12),
                Text('Caméra non disponible\n(Simulateur)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: KaliColors.textSecondary(widget.mode))),
                const SizedBox(height: 8),
                Text('Utilisez le champ ci-dessus pour entrer\nun code-barres manuellement.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(widget.mode).withOpacity(0.6))),
              ]))
            : Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: KaliColors.primary(widget.mode), width: 2),
                ),
                clipBehavior: Clip.hardEdge,
                child: MobileScanner(
                  controller: controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error, child) {
                    // Camera failed → show fallback
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && !_cameraError) setState(() => _cameraError = true);
                    });
                    return const SizedBox.shrink();
                  },
                ),
              ),
        ),

        if (!_cameraError)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text('Placez le code-barres dans le cadre',
              style: TextStyle(color: KaliColors.textSecondary(widget.mode), fontSize: 13)),
          ),
      ],
    );
  }
}


class _BarcodeResultModal extends ConsumerWidget {
  final String code;
  final String slot;
  final DualMode mode;
  const _BarcodeResultModal({required this.code, required this.mode, required this.slot});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(barcodeProductProvider(code));
    final l10n = AppLocalizations.of(context)!;
    
    return Container(
      height: 450,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: KaliColors.card(mode),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
                Icon(Icons.error_outline, size: 48, color: KaliColors.limitExceeded),
                const SizedBox(height: 16),
                Text('${l10n.barcodeError}\nCode: $code', 
                    textAlign: TextAlign.center,
                    style: TextStyle(color: KaliColors.text(mode))),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Fermer"))
            ]
        )),
        data: (product) {
            if (product.isEmpty) {
                 return Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        const Icon(Icons.help_outline, size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(l10n.barcodeUnknown, style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 8),
                        Text('Code: $code', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Fermer"))
                    ]
                 ));
            }
            
            // Handle both OFF raw format and our normalized format
            final pData = product.containsKey('product') ? product['product'] : product;
            final name = pData['name'] ?? pData['product_name'] ?? pData['product_name_fr'] ?? 'Produit scanné';
            final brand = pData['brand'] ?? pData['brands'] ?? '';
            
            // Normalized format (our fallback/normalized response)
            double cal, prot, carbs, fat;
            if (pData.containsKey('calories')) {
              cal = (pData['calories'] ?? 0).toDouble();
              prot = (pData['protein'] ?? 0).toDouble();
              carbs = (pData['carbs'] ?? 0).toDouble();
              fat = (pData['fat'] ?? 0).toDouble();
            } else {
              // OFF raw format
              final nutriments = pData['nutriments'] ?? {};
              cal = (nutriments['energy-kcal_100g'] ?? nutriments['energy-kcal'] ?? 0).toDouble();
              prot = (nutriments['proteins_100g'] ?? nutriments['proteins'] ?? 0).toDouble();
              carbs = (nutriments['carbohydrates_100g'] ?? nutriments['carbohydrates'] ?? 0).toDouble();
              fat = (nutriments['fat_100g'] ?? nutriments['fat'] ?? 0).toDouble();
            }

            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 24),
                    Text(l10n.barcodeDetected, style: TextStyle(color: KaliColors.textSecondary(mode))),
                    const SizedBox(height: 8),
                    Text(name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: KaliColors.text(mode)), maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (brand.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(brand, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
                    ],
                    const SizedBox(height: 16),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                            _MacroItem(l10n.dashboardCalories, '${cal.round()}', 'kcal', mode),
                            _MacroItem(l10n.dashboardProteins, '${prot.round()}', 'g', mode),
                            _MacroItem(l10n.dashboardCarbs, '${carbs.round()}', 'g', mode),
                            _MacroItem(l10n.dashboardFat, '${fat.round()}', 'g', mode),
                        ]
                    ),
                    const Spacer(),
                    ElevatedButton(
                        onPressed: () async {
                           final controller = ref.read(logMealControllerProvider.notifier);
                           await controller.logMeal(
                                date: DateTime.now(),
                                mealSlot: slot,
                                foodLabel: name,
                                portionG: 100, 
                                calories: cal,
                                protein: prot,
                                carbs: carbs,
                                fat: fat,
                           );
                           if (context.mounted) {
                               Navigator.of(context).pop();
                               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.addMealAdded)));
                           }
                        },
                        child: Text(l10n.barcodeAddButton),
                    ),
                ],
            );
        },
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
    final String label, val, unit;
    final DualMode mode;
    const _MacroItem(this.label, this.val, this.unit, this.mode);
    @override
    Widget build(BuildContext context) {
        return Column(children: [
            Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: KaliColors.primary(mode))),
            Text(unit, style: TextStyle(fontSize: 12, color: KaliColors.textSecondary(mode))),
            Text(label, style: TextStyle(fontSize: 10, color: KaliColors.textSecondary(mode))),
        ]);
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
          onPressed: () => context.go('/home/market-lens'), // Fixed route
          icon: const Icon(Icons.camera_alt),
          label: const Text('Ouvrir la caméra'),
        ),
      ],
    ));
  }
}
