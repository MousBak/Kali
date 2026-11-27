// ========================
// KALI — Paywall / Abonnement Premium
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen>
    with SingleTickerProviderStateMixin {
  bool _isAnnual = true; // default to annual (best value)
  bool _isLoading = false;
  late AnimationController _shimmerCtrl;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _shimmerAnim = CurvedAnimation(parent: _shimmerCtrl, curve: Curves.linear);
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSubscribe() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500)); // Mock payment
    if (mounted) {
      setState(() => _isLoading = false);
      _showSuccessSheet();
    }
  }

  void _showSuccessSheet() {
    final mode = ref.read(dualModeProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (_) => _SuccessSheet(
        mode: mode,
        onDone: () {
          Navigator.pop(context);
          context.pop(); // Back to previous screen
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      body: CustomScrollView(
        slivers: [
          // ── Header ───────────────────────────────────────────────
          SliverToBoxAdapter(child: _buildHeader(mode)),

          // ── Features list ─────────────────────────────────────────
          SliverToBoxAdapter(child: _buildFeatures(mode)),

          // ── Plan selector ─────────────────────────────────────────
          SliverToBoxAdapter(child: _buildPlanSelector(mode)),

          // ── CTA & Footer ──────────────────────────────────────────
          SliverToBoxAdapter(child: _buildCTA(mode)),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader(DualMode mode) {
    return Stack(
      children: [
        // Background gradient
        Container(
          height: 260,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                KaliColors.primary(mode).withOpacity(0.9),
                KaliColors.primary(mode).withOpacity(0.4),
                KaliColors.background(mode),
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
        ),

        SafeArea(
          child: Column(children: [
            // Close button
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.close, color: KaliColors.text(mode)),
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),

            // Crown + text
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _shimmerAnim,
              builder: (_, child) {
                return ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: const [Color(0xFFFFD700), Color(0xFFFFF4B0), Color(0xFFFFD700)],
                    stops: [
                      (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                      _shimmerAnim.value.clamp(0.0, 1.0),
                      (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ).createShader(bounds),
                  child: child!,
                );
              },
              child: const Text('👑', style: TextStyle(fontSize: 52)),
            ),
            const SizedBox(height: 12),
            Text('KALI Premium', style: GoogleFonts.outfit(
              fontSize: 32, fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [Shadow(color: KaliColors.primary(mode).withOpacity(0.8), blurRadius: 20)],
            )),
            const SizedBox(height: 8),
            Text(
              'Débloquez tout le potentiel de votre coach IA',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14, color: Colors.white.withOpacity(0.85),
              ),
            ),
          ]),
        ),
      ],
    );
  }

  // ─── Features ──────────────────────────────────────────────────────────────
  Widget _buildFeatures(DualMode mode) {
    const features = [
      (Icons.all_inclusive_rounded, 'Suivi illimité', 'Journal alimentaire sans restrictions', true),
      (Icons.smart_toy_rounded, 'Coach IA avancé', 'Plans personnalisés & analyses détaillées', true),
      (Icons.qr_code_scanner, 'Scanner illimité', 'Market Lens + Fridge Scan sans limite', true),
      (Icons.insights_rounded, 'Analytics premium', 'Graphiques détaillés & tendances', true),
      (Icons.notifications_active_rounded, 'Rappels intelligents', 'Notifications adaptées à vos objectifs', true),
      (Icons.cloud_sync_rounded, 'Sync multi-appareils', 'Vos données partout, toujours', true),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tout inclus avec Premium', style: GoogleFonts.outfit(
            fontSize: 18, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
          )),
          const SizedBox(height: 16),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: KaliColors.primary(mode).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(f.$1, color: KaliColors.primary(mode), size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.$2, style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
                )),
                Text(f.$3, style: TextStyle(fontSize: 12, color: KaliColors.textSecondary(mode))),
              ])),
              Icon(Icons.check_circle_rounded, color: KaliColors.primary(mode), size: 20),
            ]),
          )),
        ],
      ),
    );
  }

  // ─── Plan Selector ─────────────────────────────────────────────────────────
  Widget _buildPlanSelector(DualMode mode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choisissez votre plan', style: GoogleFonts.outfit(
            fontSize: 18, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
          )),
          const SizedBox(height: 16),

          // Annual plan
          _PlanCard(
            selected: _isAnnual,
            badge: '🏆 Le meilleur rapport',
            title: 'Annuel',
            price: '59,99€',
            sub: '4,99€ / mois • 2 mois offerts',
            savings: '-50%',
            onTap: () => setState(() => _isAnnual = true),
            mode: mode,
          ),
          const SizedBox(height: 12),

          // Monthly plan
          _PlanCard(
            selected: !_isAnnual,
            badge: null,
            title: 'Mensuel',
            price: '9,99€',
            sub: 'par mois • résiliation libre',
            savings: null,
            onTap: () => setState(() => _isAnnual = false),
            mode: mode,
          ),
        ],
      ),
    );
  }

  // ─── CTA ───────────────────────────────────────────────────────────────────
  Widget _buildCTA(DualMode mode) {
    final price = _isAnnual ? '59,99€ / an' : '9,99€ / mois';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(children: [
        // Trial note
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: KaliColors.primary(mode).withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: KaliColors.primary(mode).withOpacity(0.25)),
          ),
          child: Row(children: [
            Icon(Icons.verified_outlined, color: KaliColors.primary(mode), size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(
              '7 jours gratuits • Aucune charge avant la fin de l\'essai',
              style: TextStyle(fontSize: 13, color: KaliColors.text(mode)),
            )),
          ]),
        ),
        const SizedBox(height: 20),

        // Main CTA button
        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _onSubscribe,
            style: ElevatedButton.styleFrom(
              backgroundColor: KaliColors.primary(mode),
              disabledBackgroundColor: KaliColors.primary(mode).withOpacity(0.6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              shadowColor: KaliColors.primary(mode).withOpacity(0.4),
            ),
            child: _isLoading
              ? const SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                )
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('Essayer gratuitement 7 jours', style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white,
                  )),
                  Text('puis $price', style: TextStyle(
                    fontSize: 11, color: Colors.white.withOpacity(0.8),
                  )),
                ]),
          ),
        ),
        const SizedBox(height: 16),

        // Restore
        TextButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aucun abonnement actif à restaurer.')),
          ),
          child: Text('Restaurer un achat', style: TextStyle(
            color: KaliColors.textSecondary(mode), fontSize: 13,
          )),
        ),
        const SizedBox(height: 4),

        // Legal
        Text(
          'Résiliation possible à tout moment • Conditions & CGU',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: KaliColors.textSecondary(mode).withOpacity(0.5)),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PLAN CARD
// ─────────────────────────────────────────────────────────────────────────────
class _PlanCard extends StatelessWidget {
  final bool selected;
  final String? badge, savings;
  final String title, price, sub;
  final VoidCallback onTap;
  final DualMode mode;

  const _PlanCard({
    required this.selected, this.badge, this.savings,
    required this.title, required this.price, required this.sub,
    required this.onTap, required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? KaliColors.primary(mode).withOpacity(0.10) : KaliColors.card(mode),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? KaliColors.primary(mode) : KaliColors.border,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(color: KaliColors.primary(mode).withOpacity(0.2), blurRadius: 16),
          ] : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  gradient: KaliColors.gradient(mode),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badge!, style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white,
                )),
              ),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: GoogleFonts.outfit(
                  fontSize: 17, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
                )),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode))),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(price, style: GoogleFonts.outfit(
                  fontSize: 20, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
                )),
                if (savings != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(savings!, style: const TextStyle(
                      color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold,
                    )),
                  ),
              ]),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22, height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? KaliColors.primary(mode) : Colors.transparent,
                  border: Border.all(
                    color: selected ? KaliColors.primary(mode) : KaliColors.border,
                    width: 2,
                  ),
                ),
                child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUCCESS SHEET
// ─────────────────────────────────────────────────────────────────────────────
class _SuccessSheet extends StatelessWidget {
  final DualMode mode;
  final VoidCallback onDone;
  const _SuccessSheet({required this.mode, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 40),
      decoration: BoxDecoration(
        color: KaliColors.card(mode),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Handle
        Container(width: 40, height: 4, decoration: BoxDecoration(
          color: KaliColors.border, borderRadius: BorderRadius.circular(2),
        )),
        const SizedBox(height: 32),

        // Success icon
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: KaliColors.gradient(mode),
            boxShadow: [BoxShadow(
              color: KaliColors.primary(mode).withOpacity(0.4),
              blurRadius: 30, offset: const Offset(0, 10),
            )],
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 24),

        Text('Bienvenue dans\nKALI Premium !', textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 26, fontWeight: FontWeight.bold, color: KaliColors.text(mode), height: 1.2,
          )),
        const SizedBox(height: 12),
        Text(
          'Votre essai gratuit de 7 jours commence maintenant.\nProfitez de toutes les fonctionnalités sans limite.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: KaliColors.textSecondary(mode), height: 1.5),
        ),
        const SizedBox(height: 32),

        SizedBox(
          width: double.infinity, height: 54,
          child: ElevatedButton(
            onPressed: onDone,
            style: ElevatedButton.styleFrom(
              backgroundColor: KaliColors.primary(mode),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text('Commencer !',
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ]),
    );
  }
}
