// ========================
// KALI — Onboarding Flow (5 étapes)
// 1. Welcome → 2. Objectif → 3. Profil (nom/poids/taille) → 4. Mode → 5. Compte
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/core/storage/secure_storage.dart';
import 'package:kali_app/l10n/app_localizations.dart';
import 'package:dio/dio.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentPage = 0;
  final _pageController = PageController();
  static const int _totalSteps = 4; // steps after welcome (1-4)

  // User data collected through onboarding
  String _selectedGoal = 'weight_loss';
  DualMode _selectedMode = DualMode.dark;
  double _weight = 70;
  double _height = 170;
  String _activityLevel = 'moderately_active';
  String _name = '';

  // Auth
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  String? _authError;

  @override
  void dispose() {
    _pageController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _onNext() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    setState(() => _currentPage++);
  }

  Future<void> _onStart() async {
    setState(() { _isLoading = true; _authError = null; });

    try {
      final client = ref.read(apiClientProvider);

      // 1. Register or login
      final email = _emailCtrl.text.trim();
      final password = _passwordCtrl.text.trim();

      Response registerResp;
      if (email.isEmpty || password.isEmpty) {
        // Anonymous registration for demo
        registerResp = await client.post('/auth/anonymous');
      } else {
        try {
          registerResp = await client.post('/auth/register', data: {
            'email': email,
            'password': password,
          });
        } on DioException catch (e) {
          if (e.response?.statusCode == 400) {
            // Email already exists → try login instead
            try {
              final loginResp = await client.dio.post('/auth/login',
                data: 'username=${Uri.encodeComponent(email)}&password=${Uri.encodeComponent(password)}',
                options: Options(contentType: 'application/x-www-form-urlencoded'),
              );
              registerResp = loginResp;
            } on DioException catch (loginErr) {
              final detail = loginErr.response?.data?['detail'] ?? '';
              if (detail == 'Incorrect email or password') {
                setState(() { _authError = 'Mot de passe incorrect pour cet email.'; _isLoading = false; });
              } else {
                setState(() { _authError = 'Erreur de connexion. Réessayez.'; _isLoading = false; });
              }
              return;
            }
          } else {
            rethrow;
          }
        }
      }

      final token = registerResp.data['access_token'];
      if (token == null) throw Exception('No token received');

      // 2. Save token (in MVP, token = user UUID)
      final storage = ref.read(authRepositoryProvider);
      await storage.saveSession(token, token);
      await storage.saveMode(_selectedMode == DualMode.light ? 'light' : 'dark');

      // 3. Save profile — client interceptor reads token from secure storage dynamically
      await client.put('/user/profile', data: {
        'name': _name.isEmpty ? 'Utilisateur KALI' : _name,
        'weight_kg': _weight,
        'height_cm': _height,
        'activity_level': _activityLevel,
        'goal': _selectedGoal,
        'mode': _selectedMode == DualMode.light ? 'light' : 'dark',
      });

      // 5. Update app mode
      ref.read(dualModeProvider.notifier).state = _selectedMode;

      if (mounted) context.go('/home');
    } on DioException catch (e) {
      final msg = e.response?.data?['detail'] ?? 'Erreur réseau';
      setState(() { _authError = msg.toString(); _isLoading = false; });
    } catch (e) {
      setState(() { _authError = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar (hidden on welcome page)
            if (_currentPage > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: _StepProgress(
                  currentStep: _currentPage,
                  totalSteps: _totalSteps,
                  mode: mode,
                ),
              ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // 0 — Welcome
                  _WelcomePage(onNext: _onNext, mode: mode),
                  // 1 — Goal
                  _GoalPage(
                    selectedGoal: _selectedGoal,
                    onSelect: (val) => setState(() {
                      _selectedGoal = val;
                      _selectedMode = val == 'muscle_gain' ? DualMode.dark : DualMode.dark;
                    }),
                    onNext: _onNext,
                    mode: mode,
                  ),
                  // 2 — Profile
                  _ProfilePage(
                    name: _name,
                    weight: _weight,
                    height: _height,
                    activity: _activityLevel,
                    onName: (v) => setState(() => _name = v),
                    onWeight: (v) => setState(() => _weight = v),
                    onHeight: (v) => setState(() => _height = v),
                    onActivity: (v) => setState(() => _activityLevel = v),
                    onNext: _onNext,
                    mode: mode,
                  ),
                  // 3 — Mode
                  _ModePage(
                    selectedMode: _selectedMode,
                    onSelect: (val) => setState(() => _selectedMode = val),
                    onNext: _onNext,
                    mode: mode,
                    recommendedMode: _selectedGoal == 'muscle_gain' ? DualMode.dark : DualMode.dark,
                  ),
                  // 4 — Account creation
                  _AccountPage(
                    emailCtrl: _emailCtrl,
                    passwordCtrl: _passwordCtrl,
                    isLoading: _isLoading,
                    error: _authError,
                    onStart: _onStart,
                    mode: mode,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 0 — WELCOME
// ─────────────────────────────────────────────────────────────────────────────
class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;
  final DualMode mode;
  const _WelcomePage({required this.onNext, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: Column(
        children: [
          const Spacer(flex: 2),

          // Logo K
          Container(
            width: 110, height: 110,
            decoration: BoxDecoration(
              gradient: KaliColors.gradient(DualMode.dark),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: KaliColors.primary(DualMode.dark).withOpacity(0.45),
                  blurRadius: 40, offset: const Offset(0, 16),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text('K', style: GoogleFonts.outfit(
              fontSize: 60, fontWeight: FontWeight.bold, color: Colors.white,
            )),
          ),

          const SizedBox(height: 40),

          Text('Bienvenue sur KALI', style: GoogleFonts.outfit(
            fontSize: 30, fontWeight: FontWeight.bold,
            color: KaliColors.text(mode),
          )),
          const SizedBox(height: 14),
          Text(
            'Votre coach nutrition intelligent.\nAtteindre vos objectifs n\'a jamais été aussi simple.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16, color: KaliColors.textSecondary(mode), height: 1.6,
            ),
          ),

          const SizedBox(height: 40),

          // Features
          _FeatureRow(icon: '🔥', label: 'Suivi calorique en temps réel', mode: mode),
          const SizedBox(height: 12),
          _FeatureRow(icon: '🤖', label: 'Coach IA personnalisé', mode: mode),
          const SizedBox(height: 12),
          _FeatureRow(icon: '📷', label: 'Scanner produits instantané', mode: mode),

          const Spacer(flex: 3),

          _KButton(label: "Commencer →", onTap: onNext, mode: mode),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String icon, label;
  final DualMode mode;
  const _FeatureRow({required this.icon, required this.label, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: KaliColors.surface(mode),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(icon, style: const TextStyle(fontSize: 20)),
      ),
      const SizedBox(width: 14),
      Text(label, style: GoogleFonts.plusJakartaSans(
        fontSize: 15, color: KaliColors.text(mode), fontWeight: FontWeight.w500,
      )),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 1 — OBJECTIF
// ─────────────────────────────────────────────────────────────────────────────
class _GoalPage extends StatelessWidget {
  final String selectedGoal;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;
  final DualMode mode;

  const _GoalPage({
    required this.selectedGoal, required this.onSelect,
    required this.onNext, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Quel est votre\nobjectif ?', style: GoogleFonts.outfit(
            fontSize: 28, fontWeight: FontWeight.bold, color: KaliColors.text(mode), height: 1.2,
          )),
          const SizedBox(height: 8),
          Text('KALI adaptera votre plan nutritionnel', style: GoogleFonts.plusJakartaSans(
            fontSize: 15, color: KaliColors.textSecondary(mode),
          )),
          const SizedBox(height: 32),

          _GoalCard(
            selected: selectedGoal == 'weight_loss',
            icon: '🔥', title: 'Perte de poids',
            subtitle: 'Déficit calorique ciblé',
            onTap: () => onSelect('weight_loss'), mode: mode,
          ),
          const SizedBox(height: 12),
          _GoalCard(
            selected: selectedGoal == 'maintenance',
            icon: '⚖️', title: 'Maintien du poids',
            subtitle: 'Équilibre et bien-être',
            onTap: () => onSelect('maintenance'), mode: mode,
          ),
          const SizedBox(height: 12),
          _GoalCard(
            selected: selectedGoal == 'muscle_gain',
            icon: '💪', title: 'Prise de masse',
            subtitle: 'Surplus calorique & protéines',
            badge: 'POPULAIRE',
            onTap: () => onSelect('muscle_gain'), mode: mode,
          ),
        ]),
      )),
      Padding(
        padding: const EdgeInsets.all(24),
        child: _KButton(label: 'Suivant', onTap: onNext, mode: mode),
      ),
    ]);
  }
}

class _GoalCard extends StatelessWidget {
  final bool selected;
  final String icon, title, subtitle;
  final String? badge;
  final VoidCallback onTap;
  final DualMode mode;
  const _GoalCard({
    required this.selected, required this.icon, required this.title,
    required this.subtitle, this.badge, required this.onTap, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? KaliColors.primary(mode).withOpacity(0.12) : KaliColors.card(mode),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? KaliColors.primary(mode) : KaliColors.border,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(color: KaliColors.primary(mode).withOpacity(0.2), blurRadius: 16),
          ] : [],
        ),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: KaliColors.primary(mode),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(badge!, style: const TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1,
                )),
              ),
            Text(title, style: GoogleFonts.outfit(
              fontSize: 17, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
            )),
            const SizedBox(height: 3),
            Text(subtitle, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
          ])),
          if (selected)
            Icon(Icons.check_circle_rounded, color: KaliColors.primary(mode), size: 26),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 2 — PROFIL
// ─────────────────────────────────────────────────────────────────────────────
class _ProfilePage extends StatefulWidget {
  final String name, activity;
  final double weight, height;
  final ValueChanged<String> onName, onActivity;
  final ValueChanged<double> onWeight, onHeight;
  final VoidCallback onNext;
  final DualMode mode;

  const _ProfilePage({
    required this.name, required this.weight, required this.height,
    required this.activity, required this.onName, required this.onWeight,
    required this.onHeight, required this.onActivity,
    required this.onNext, required this.mode,
  });

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    return Column(children: [
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Votre profil', style: GoogleFonts.outfit(
            fontSize: 28, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
          )),
          const SizedBox(height: 8),
          Text('Pour personnaliser votre plan', style: TextStyle(color: KaliColors.textSecondary(mode))),
          const SizedBox(height: 28),

          // Name field
          _SectionLabel('Prénom', mode),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            onChanged: widget.onName,
            style: TextStyle(color: KaliColors.text(mode), fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Comment vous appelle-t-on ?',
              hintStyle: TextStyle(color: KaliColors.textSecondary(mode).withOpacity(0.5)),
              prefixIcon: Icon(Icons.person_outline, color: KaliColors.primary(mode)),
              filled: true,
              fillColor: KaliColors.surface(mode),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: KaliColors.primary(mode), width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Weight slider
          _SectionLabel('Poids', mode),
          const SizedBox(height: 8),
          _SliderCard(
            value: widget.weight, unit: 'kg', min: 40, max: 180,
            color: KaliColors.primary(mode),
            onChanged: widget.onWeight, mode: mode,
          ),
          const SizedBox(height: 16),

          // Height slider
          _SectionLabel('Taille', mode),
          const SizedBox(height: 8),
          _SliderCard(
            value: widget.height, unit: 'cm', min: 140, max: 220,
            color: const Color(0xFF5C6BC0),
            onChanged: widget.onHeight, mode: mode,
          ),
          const SizedBox(height: 24),

          // Activity level
          _SectionLabel('Niveau d\'activité', mode),
          const SizedBox(height: 12),
          ...[ 
            ('🛋️', 'Sédentaire', 'sedentary', 'Travail de bureau, peu de sport'),
            ('🚶', 'Légèrement actif', 'lightly_active', '1-3 séances / semaine'),
            ('🏃', 'Modérément actif', 'moderately_active', '3-5 séances / semaine'),
            ('⚡', 'Très actif', 'very_active', '6-7 séances / semaine'),
          ].map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ActivityTile(
              icon: item.$1, label: item.$2, sub: item.$3,
              value: item.$3, groupValue: widget.activity,
              onTap: () => widget.onActivity(item.$3),
              mode: mode,
            ),
          )),
        ]),
      )),
      Padding(
        padding: const EdgeInsets.all(24),
        child: _KButton(label: 'Suivant', onTap: widget.onNext, mode: mode),
      ),
    ]);
  }
}

class _ActivityTile extends StatelessWidget {
  final String icon, label, sub, value, groupValue;
  final VoidCallback onTap;
  final DualMode mode;
  const _ActivityTile({
    required this.icon, required this.label, required this.sub,
    required this.value, required this.groupValue,
    required this.onTap, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? KaliColors.primary(mode).withOpacity(0.12) : KaliColors.card(mode),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? KaliColors.primary(mode) : KaliColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: GoogleFonts.outfit(
              fontSize: 14, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
            )),
            Text(sub, style: TextStyle(fontSize: 12, color: KaliColors.textSecondary(mode))),
          ])),
          if (selected)
            Icon(Icons.check_circle, color: KaliColors.primary(mode), size: 20),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 3 — MODE
// ─────────────────────────────────────────────────────────────────────────────
class _ModePage extends StatelessWidget {
  final DualMode selectedMode, mode, recommendedMode;
  final ValueChanged<DualMode> onSelect;
  final VoidCallback onNext;

  const _ModePage({
    required this.selectedMode, required this.onSelect, required this.onNext,
    required this.mode, required this.recommendedMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Choisissez\nvotre mode', style: GoogleFonts.outfit(
            fontSize: 28, fontWeight: FontWeight.bold, color: KaliColors.text(mode), height: 1.25,
          )),
          const SizedBox(height: 8),
          Text('Vous pourrez le changer plus tard', style: TextStyle(color: KaliColors.textSecondary(mode))),
          const SizedBox(height: 32),

          _ModeCard(
            selected: selectedMode == DualMode.light,
            icon: '🌿', title: 'Mode Santé',
            subtitle: 'Thème clair, orientation bien-être et équilibre',
            badge: recommendedMode == DualMode.light ? 'RECOMMANDÉ' : null,
            onTap: () => onSelect(DualMode.light), mode: mode,
          ),
          const SizedBox(height: 16),
          _ModeCard(
            selected: selectedMode == DualMode.dark,
            icon: '⚡', title: 'Mode Performance',
            subtitle: 'Thème sombre, focus sport et muscu',
            badge: recommendedMode == DualMode.dark ? 'RECOMMANDÉ' : null,
            onTap: () => onSelect(DualMode.dark), mode: mode,
          ),
        ]),
      )),
      Padding(
        padding: const EdgeInsets.all(24),
        child: _KButton(label: 'Suivant', onTap: onNext, mode: mode),
      ),
    ]);
  }
}

class _ModeCard extends StatelessWidget {
  final bool selected;
  final String icon, title, subtitle;
  final String? badge;
  final VoidCallback onTap;
  final DualMode mode;
  const _ModeCard({
    required this.selected, required this.icon, required this.title,
    required this.subtitle, this.badge, required this.onTap, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? KaliColors.primary(mode).withOpacity(0.12) : KaliColors.card(mode),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? KaliColors.primary(mode) : KaliColors.border,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(color: KaliColors.primary(mode).withOpacity(0.18), blurRadius: 20),
          ] : [],
        ),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: KaliColors.primary(mode),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(badge!, style: const TextStyle(
                  fontSize: 9, color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1,
                )),
              ),
            Text(title, style: GoogleFonts.outfit(
              fontSize: 18, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
            )),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
          ])),
          if (selected)
            Icon(Icons.check_circle_rounded, color: KaliColors.primary(mode), size: 28),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 4 — COMPTE
// ─────────────────────────────────────────────────────────────────────────────
class _AccountPage extends StatefulWidget {
  final TextEditingController emailCtrl, passwordCtrl;
  final bool isLoading;
  final String? error;
  final Future<void> Function() onStart;
  final DualMode mode;

  const _AccountPage({
    required this.emailCtrl, required this.passwordCtrl,
    required this.isLoading, required this.error,
    required this.onStart, required this.mode,
  });

  @override
  State<_AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<_AccountPage> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Créer votre\ncompte', style: GoogleFonts.outfit(
          fontSize: 28, fontWeight: FontWeight.bold, color: KaliColors.text(mode), height: 1.25,
        )),
        const SizedBox(height: 8),
        Text('Ou continuez sans compte', style: TextStyle(color: KaliColors.textSecondary(mode))),
        const SizedBox(height: 32),

        // Email
        _FormField(
          controller: widget.emailCtrl,
          label: 'Email', hint: 'vous@exemple.com',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          mode: mode,
        ),
        const SizedBox(height: 16),

        // Password
        TextField(
          controller: widget.passwordCtrl,
          obscureText: _obscure,
          style: TextStyle(color: KaliColors.text(mode)),
          decoration: InputDecoration(
            labelText: 'Mot de passe',
            hintText: 'Min. 8 caractères',
            hintStyle: TextStyle(color: KaliColors.textSecondary(mode).withOpacity(0.5)),
            labelStyle: TextStyle(color: KaliColors.textSecondary(mode)),
            prefixIcon: Icon(Icons.lock_outline, color: KaliColors.primary(mode)),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                color: KaliColors.textSecondary(mode)),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            filled: true,
            fillColor: KaliColors.surface(mode),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: KaliColors.primary(mode), width: 2),
            ),
          ),
        ),

        // Error
        if (widget.error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.error!, style: const TextStyle(color: Colors.red, fontSize: 13))),
            ]),
          ),
        ],

        const SizedBox(height: 32),

        // Create account button
        _KButton(
          label: widget.isLoading ? '...' : 'Créer mon compte',
          onTap: widget.isLoading ? () {} : widget.onStart,
          mode: mode,
        ),

        const SizedBox(height: 16),

        // Skip button
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: widget.isLoading ? null : widget.onStart,
            child: Text(
              'Continuer sans compte →',
              style: TextStyle(color: KaliColors.textSecondary(mode), fontSize: 14),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Privacy note
        Text(
          '🔒 Vos données restent privées et sécurisées.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: KaliColors.textSecondary(mode).withOpacity(0.6)),
        ),
      ]),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final DualMode mode;
  const _FormField({
    required this.controller, required this.label, required this.hint,
    required this.icon, this.keyboardType, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: KaliColors.text(mode)),
      decoration: InputDecoration(
        labelText: label, hintText: hint,
        hintStyle: TextStyle(color: KaliColors.textSecondary(mode).withOpacity(0.5)),
        labelStyle: TextStyle(color: KaliColors.textSecondary(mode)),
        prefixIcon: Icon(icon, color: KaliColors.primary(mode)),
        filled: true,
        fillColor: KaliColors.surface(mode),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: KaliColors.primary(mode), width: 2),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED COMPONENTS
// ─────────────────────────────────────────────────────────────────────────────

class _StepProgress extends StatelessWidget {
  final int currentStep, totalSteps;
  final DualMode mode;
  const _StepProgress({required this.currentStep, required this.totalSteps, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Row(children: List.generate(totalSteps, (i) {
      final active = (i + 1) <= currentStep;
      return Expanded(child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        height: 5,
        decoration: BoxDecoration(
          color: active ? KaliColors.primary(mode) : KaliColors.surface(mode).withOpacity(0.4),
          borderRadius: BorderRadius.circular(3),
          boxShadow: active ? [
            BoxShadow(color: KaliColors.primary(mode).withOpacity(0.4), blurRadius: 6),
          ] : null,
        ),
      ));
    }));
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final DualMode mode;
  const _SectionLabel(this.text, this.mode);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: GoogleFonts.plusJakartaSans(
      fontSize: 13, fontWeight: FontWeight.w600,
      color: KaliColors.textSecondary(mode), letterSpacing: 0.5,
    ));
  }
}

class _SliderCard extends StatelessWidget {
  final double value, min, max;
  final String unit;
  final Color color;
  final ValueChanged<double> onChanged;
  final DualMode mode;
  const _SliderCard({
    required this.value, required this.unit, required this.min,
    required this.max, required this.color, required this.onChanged, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: KaliColors.card(mode),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KaliColors.border),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${value.round()}', style: GoogleFonts.outfit(
            fontSize: 32, fontWeight: FontWeight.bold, color: color,
          )),
          Text(unit, style: TextStyle(fontSize: 16, color: KaliColors.textSecondary(mode))),
        ]),
        Row(children: [
          GestureDetector(
            onTap: () => onChanged((value - 1).clamp(min, max)),
            child: Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: KaliColors.surface(mode), shape: BoxShape.circle,
                border: Border.all(color: KaliColors.border),
              ),
              child: Icon(Icons.remove, size: 16, color: KaliColors.text(mode)),
            ),
          ),
          Expanded(child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: color,
              inactiveTrackColor: KaliColors.surface(mode),
              thumbColor: color,
              overlayColor: color.withOpacity(0.15),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            ),
            child: Slider(value: value, min: min, max: max, onChanged: onChanged),
          )),
          GestureDetector(
            onTap: () => onChanged((value + 1).clamp(min, max)),
            child: Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: KaliColors.surface(mode), shape: BoxShape.circle,
                border: Border.all(color: KaliColors.border),
              ),
              child: Icon(Icons.add, size: 16, color: KaliColors.text(mode)),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _KButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final DualMode mode;
  const _KButton({required this.label, required this.onTap, required this.mode});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: KaliColors.primary(mode),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(label, style: GoogleFonts.outfit(
          fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white,
        )),
      ),
    );
  }
}
