// ========================
// KALI — Écran d'Onboarding
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentPage = 0;
  final _pageController = PageController();
  
  // Données onboarding
  String _selectedGoal = 'weight_loss';
  DualMode _selectedMode = DualMode.light;
  double _weight = 70;
  double _height = 170;
  String _activityLevel = 'moderately_active';

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: List.generate(4, (index) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: index <= _currentPage
                          ? KaliColors.primary(mode)
                          : KaliColors.card(mode),
                    ),
                  ),
                )),
              ),
            ),
            
            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomePage(theme, mode),
                  _buildGoalPage(theme, mode),
                  _buildProfilePage(theme, mode),
                  _buildModePage(theme, mode),
                ],
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Retour'),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _onNext,
                    child: Text(_currentPage == 3 ? 'Commencer' : 'Suivant'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage(ThemeData theme, DualMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo animé
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              gradient: KaliColors.gradient(mode),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: KaliColors.primary(mode).withOpacity(0.3),
                  blurRadius: 30, offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Center(
              child: Text('K', style: TextStyle(
                fontSize: 60, fontWeight: FontWeight.w700, color: Colors.white,
              )),
            ),
          ),
          const SizedBox(height: 40),
          Text('Bienvenue sur KALI', style: theme.textTheme.displayMedium),
          const SizedBox(height: 12),
          Text(
            'Ne comptez plus. Vivez.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: KaliColors.textSecondary(mode),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'La première IA qui pilote votre nutrition automatiquement.\nFini le stress des calories.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildGoalPage(ThemeData theme, DualMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text('Quel est votre objectif ?', style: theme.textTheme.displaySmall),
          const SizedBox(height: 8),
          Text('Pas de jugement, juste de la précision.', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 32),
          _goalCard('weight_loss', '🌱', 'Perte de poids', 'Retrouver votre forme, en douceur', mode),
          const SizedBox(height: 12),
          _goalCard('maintenance', '⚖️', 'Maintien', 'Garder le cap sans effort', mode),
          const SizedBox(height: 12),
          _goalCard('muscle_gain', '💪', 'Prise de masse', 'Construire du muscle, loguer la perf', mode),
        ],
      ),
    );
  }

  Widget _goalCard(String value, String emoji, String title, String subtitle, DualMode mode) {
    final selected = _selectedGoal == value;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedGoal = value;
        if (value == 'muscle_gain') {
          _selectedMode = DualMode.dark;
        } else {
          _selectedMode = DualMode.light;
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? KaliColors.primary(mode).withOpacity(0.1) : KaliColors.card(mode),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? KaliColors.primary(mode) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, color: KaliColors.primary(mode)),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePage(ThemeData theme, DualMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text('Parlez-nous de vous', style: theme.textTheme.displaySmall),
            const SizedBox(height: 32),
            Text('Poids actuel', style: theme.textTheme.titleMedium),
            Slider(
              value: _weight, min: 40, max: 150,
              divisions: 110,
              label: '${_weight.round()} kg',
              activeColor: KaliColors.primary(mode),
              onChanged: (v) => setState(() => _weight = v),
            ),
            Center(child: Text('${_weight.round()} kg', style: theme.textTheme.headlineMedium)),
            const SizedBox(height: 24),
            Text('Taille', style: theme.textTheme.titleMedium),
            Slider(
              value: _height, min: 140, max: 210,
              divisions: 70,
              label: '${_height.round()} cm',
              activeColor: KaliColors.primary(mode),
              onChanged: (v) => setState(() => _height = v),
            ),
            Center(child: Text('${_height.round()} cm', style: theme.textTheme.headlineMedium)),
            const SizedBox(height: 24),
            Text('Niveau d\'activité', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                _activityChip('sedentary', 'Sédentaire', mode),
                _activityChip('lightly_active', 'Légèrement actif', mode),
                _activityChip('moderately_active', 'Modéré', mode),
                _activityChip('very_active', 'Très actif', mode),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _activityChip(String value, String label, DualMode mode) {
    final selected = _activityLevel == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _activityLevel = value),
      selectedColor: KaliColors.primary(mode).withOpacity(0.2),
    );
  }

  Widget _buildModePage(ThemeData theme, DualMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text('Votre mode KALI', style: theme.textTheme.displaySmall),
          const SizedBox(height: 8),
          Text('Le mode adapte toute l\'expérience à votre objectif.', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 32),
          _modeCard(DualMode.light, '🌿', 'Mode LIGHT', 'Perte • Apaisant • Satiété • Flexibilité',
              KaliColors.lightGradientStart, KaliColors.lightGradientEnd),
          const SizedBox(height: 16),
          _modeCard(DualMode.dark, '🔥', 'Mode DARK', 'Masse • Énergie • Protéines • Performance',
              KaliColors.darkGradientStart, KaliColors.darkGradientEnd),
        ],
      ),
    );
  }

  Widget _modeCard(DualMode modeValue, String emoji, String title, String subtitle,
      Color gradStart, Color gradEnd) {
    final selected = _selectedMode == modeValue;
    return GestureDetector(
      onTap: () => setState(() => _selectedMode = modeValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(colors: [gradStart, gradEnd], begin: Alignment.topLeft, end: Alignment.bottomRight)
              : null,
          color: selected ? null : KaliColors.card(_selectedMode),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.white.withOpacity(0.3) : Colors.transparent, width: 2,
          ),
          boxShadow: selected ? [
            BoxShadow(color: gradStart.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
          ] : null,
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : KaliColors.text(_selectedMode),
                  )),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(
                    fontSize: 13,
                    color: selected ? Colors.white70 : KaliColors.textSecondary(_selectedMode),
                  )),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }

  void _onNext() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Onboarding terminé — appliquer le mode
      ref.read(dualModeProvider.notifier).state = _selectedMode;
      context.go('/');
    }
  }
}
