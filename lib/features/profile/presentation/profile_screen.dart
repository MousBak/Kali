// KALI — Profile Screen (Enhanced)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/features/auth/services/auth_service.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/features/profile/providers/profile_provider.dart';
import 'package:kali_app/features/home/providers/dashboard_providers.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mode = ref.watch(dualModeProvider);
    final userIdAsync = ref.watch(userProvider);
    final profileAsync = ref.watch(userProfileProvider);

    final rawName = profileAsync.valueOrNull?.name ?? '';
    final firstName = rawName.trim().split(' ').first;
    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'K';

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      appBar: AppBar(
        title: Text(l10n.profileTitle, style: GoogleFonts.outfit(
          color: KaliColors.text(mode), fontWeight: FontWeight.bold,
        )),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
        children: [

          // ── Avatar + Name ──────────────────────────────────────────────────
          Center(child: Column(children: [
            Stack(alignment: Alignment.bottomRight, children: [
              Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  gradient: KaliColors.gradient(mode),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(
                    color: KaliColors.primary(mode).withOpacity(0.35),
                    blurRadius: 16, offset: const Offset(0, 6),
                  )],
                ),
                child: Center(child: Text(initial, style: const TextStyle(
                  color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800,
                ))),
              ),
              GestureDetector(
                onTap: () {
                  final profile = profileAsync.valueOrNull;
                  if (profile != null) _showStringEdit(context, ref, mode, 'Nom', profile.name, 'name');
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: KaliColors.surface(mode),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: KaliColors.border),
                  ),
                  child: Icon(Icons.edit, size: 14, color: KaliColors.primary(mode)),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            profileAsync.when(
              data: (profile) => Column(children: [
                Text(profile?.name ?? l10n.profileDefaultUser, style: GoogleFonts.outfit(
                  fontSize: 20, fontWeight: FontWeight.w700, color: KaliColors.text(mode),
                )),
                const SizedBox(height: 4),
                Text(
                  profile?.email ?? '',
                  style: TextStyle(color: KaliColors.textSecondary(mode), fontSize: 13),
                ),
              ]),
              loading: () => const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              error: (_, __) => Text(l10n.errorNotConnected),
            ),
            const SizedBox(height: 12),
            // Mode pill
            GestureDetector(
              onTap: () {
                final profile = profileAsync.valueOrNull;
                if (profile != null) _showGoalEdit(context, ref, profile.goal);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: KaliColors.surface(mode),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: KaliColors.primary(mode).withOpacity(0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    mode == DualMode.light ? l10n.profileModeSatiety : l10n.profileModePerformance,
                    style: GoogleFonts.plusJakartaSans(
                      color: KaliColors.primary(mode), fontWeight: FontWeight.w600, fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.swap_horiz, size: 14, color: KaliColors.primary(mode)),
                ]),
              ),
            ),
          ])),

          const SizedBox(height: 24),

          // ── Premium Banner ─────────────────────────────────────────────────
          GestureDetector(
            onTap: () => context.push('/paywall'),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [KaliColors.primary(mode), const Color(0xFFFF6D00)],
                  begin: Alignment.centerLeft, end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(
                  color: KaliColors.primary(mode).withOpacity(0.35),
                  blurRadius: 20, offset: const Offset(0, 6),
                )],
              ),
              child: Row(children: [
                const Text('👑', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.profileUpgradePlus, style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white,
                  )),
                  Text(l10n.profileUpgradeSubtitle,
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85))),
                ])),
                const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
              ]),
            ),
          ),

          const SizedBox(height: 28),

          // ── Objectifs ─────────────────────────────────────────────────────
          profileAsync.when(
            data: (profile) {
              if (profile == null) return const SizedBox.shrink();
              return _ProfileSection(title: l10n.profileGoalsSection, mode: mode, children: [
                _ProfileTile(
                  icon: Icons.flag_outlined,
                  title: l10n.profileMainGoal,
                  subtitle: _goalLabel(l10n, profile.goal),
                  mode: mode,
                  onTap: () => _showGoalEdit(context, ref, l10n, profile.goal),
                ),
                _Divider(mode: mode),
                _ProfileTile(
                  icon: Icons.local_fire_department_outlined,
                  title: l10n.profileCaloriesDay,
                  subtitle: '${profile.dailyCalories} kcal',
                  mode: mode,
                  onTap: () => _showValueEdit(context, ref, mode, l10n.profileCaloriesDay, profile.dailyCalories.toString(), 'daily_calories'),
                ),
                _Divider(mode: mode),
                _RowTile(mode: mode, children: [
                  _MacroChip(l10n.dashboardProteins, '${profile.proteinTarget}g', Colors.blue, mode),
                  _MacroChip(l10n.dashboardCarbs, '${profile.carbTarget}g', Colors.amber, mode),
                  _MacroChip(l10n.dashboardFat, '${profile.fatTarget}g', Colors.purple, mode),
                ]),
                _Divider(mode: mode),
                _ProfileTile(
                  icon: Icons.monitor_weight_outlined,
                  title: l10n.profileWeight,
                  subtitle: '${profile.weight} kg',
                  mode: mode,
                  onTap: () => _showValueEdit(context, ref, mode, '${l10n.profileWeight} (kg)', profile.weight.toString(), 'weight_kg'),
                ),
                _Divider(mode: mode),
                _ProfileTile(
                  icon: Icons.height_outlined,
                  title: l10n.profileHeight,
                  subtitle: '${profile.height} cm',
                  mode: mode,
                  onTap: () => _showValueEdit(context, ref, mode, '${l10n.profileHeight} (cm)', profile.height.toString(), 'height_cm'),
                ),
              ]);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => e.toString().contains('401')
              ? const SizedBox.shrink()
              : Text('${l10n.errorGeneric}: $e', style: const TextStyle(color: Colors.red)),
          ),

          const SizedBox(height: 24),

          // ── Compte ────────────────────────────────────────────────────────
          _ProfileSection(title: l10n.profileAccountSection, mode: mode, children: [
            userIdAsync.when(
              data: (id) => id == null || id == 'temp_id'
                ? _ProfileTile(
                    icon: Icons.login,
                    title: l10n.profileLoginButton,
                    subtitle: l10n.profileLoginSubtitle,
                    mode: mode,
                    onTap: () => _showAuthModal(context, ref, mode),
                  )
                : _ProfileTile(
                    icon: Icons.logout,
                    title: l10n.profileLogoutButton,
                    subtitle: l10n.profileLogoutText,
                    isDestructive: true,
                    mode: mode,
                    onTap: () => _confirmLogout(context, ref, mode, l10n),
                  ),
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (e, _) => Padding(padding: const EdgeInsets.all(16), child: Text('${l10n.errorGeneric}: $e', style: const TextStyle(color: Colors.red))),
            ),
          ]),

          const SizedBox(height: 16),

          // ── Données ───────────────────────────────────────────────────────
          _ProfileSection(title: l10n.profileDataSection, mode: mode, children: [
            _ProfileTile(
              icon: Icons.delete_forever_outlined,
              title: l10n.profileDeleteData,
              subtitle: l10n.profileDeleteIrreversible,
              isDestructive: true,
              mode: mode,
              onTap: () => _confirmDeleteData(context, ref, mode, l10n),
            ),
          ]),

          const SizedBox(height: 24),

          // ── App version ───────────────────────────────────────────────────
          Center(child: Text(l10n.profileVersion,
            style: TextStyle(color: KaliColors.textSecondary(mode).withOpacity(0.4), fontSize: 11),
          )),
        ],
      ),
    );
  }

  String _goalLabel(AppLocalizations l10n, String goal) {
    switch (goal) {
      case 'perte_poids': return l10n.profileGoalLoseWeight;
      case 'prise_masse': return l10n.profileGoalGainMuscle;
      case 'maintien': return l10n.profileGoalMaintain;
      default: return goal;
    }
  }

  // ─── Logout with confirmation ─────────────────────────────────────────────
  void _confirmLogout(BuildContext context, WidgetRef ref, DualMode mode, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KaliColors.surface(mode),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.profileLogoutTitle, style: GoogleFonts.outfit(
          color: KaliColors.text(mode), fontWeight: FontWeight.bold,
        )),
        content: Text(
          l10n.profileLogoutText,
          style: TextStyle(color: KaliColors.textSecondary(mode)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.dialogCancel, style: TextStyle(color: KaliColors.textSecondary(mode))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authServiceProvider).logout();
              ref.invalidate(userProvider);
              ref.invalidate(userProfileProvider);
              ref.invalidate(dashboardProvider);
              if (context.mounted) context.go('/onboarding');
            },
            child: Text(l10n.profileLogoutButton),
          ),
        ],
      ),
    );
  }

  // ─── Delete data confirmation ─────────────────────────────────────────────
  void _confirmDeleteData(BuildContext context, WidgetRef ref, DualMode mode, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KaliColors.surface(mode),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.profileDeleteConfirmTitle, style: GoogleFonts.outfit(
          color: Colors.red, fontWeight: FontWeight.bold,
        )),
        content: Text(
          l10n.profileDeleteConfirmText,
          style: TextStyle(color: KaliColors.textSecondary(mode)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.dialogCancel, style: TextStyle(color: KaliColors.textSecondary(mode))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade900,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(l10n.profileFeatureInDev),
              ));
            },
            child: Text(l10n.dialogDelete),
          ),
        ],
      ),
    );
  }

  // ─── Edit dialogs ─────────────────────────────────────────────────────────
  void _showValueEdit(BuildContext context, WidgetRef ref, DualMode mode, String title, String current, String key) {
    final ctrl = TextEditingController(text: current);
    _showEditDialog(context, mode, title, TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      autofocus: true,
      style: TextStyle(color: KaliColors.text(mode)),
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)?.dialogNewValue ?? 'New value',
        labelStyle: TextStyle(color: KaliColors.textSecondary(mode)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: KaliColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: KaliColors.primary(mode))),
      ),
    ), (dialogContext) async {
      final val = double.tryParse(ctrl.text.replaceAll(',', '.'));
      if (val != null && val > 0) {
        try {
          await ref.read(apiClientProvider).put('/user/profile', data: {key: val});
          // Close dialog FIRST, before invalidating providers
          if (dialogContext.mounted) Navigator.pop(dialogContext);
          ref.invalidate(userProfileProvider);
        } catch (e) { debugPrint('Profile update error: $e'); }
      }
    });
  }

  void _showStringEdit(BuildContext context, WidgetRef ref, DualMode mode, String title, String current, String key) {
    final ctrl = TextEditingController(text: current);
    _showEditDialog(context, mode, title, TextField(
      controller: ctrl,
      autofocus: true,
      style: TextStyle(color: KaliColors.text(mode)),
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: title,
        labelStyle: TextStyle(color: KaliColors.textSecondary(mode)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: KaliColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: KaliColors.primary(mode))),
      ),
    ), (dialogContext) async {
      final val = ctrl.text.trim();
      if (val.isNotEmpty) {
        try {
          await ref.read(apiClientProvider).put('/user/profile', data: {key: val});
          // Close dialog FIRST, before invalidating providers
          if (dialogContext.mounted) Navigator.pop(dialogContext);
          ref.invalidate(userProfileProvider);
        } catch (e) { debugPrint('Profile update error: $e'); }
      }
    });
  }

  void _showEditDialog(BuildContext context, DualMode mode, String title, Widget content, void Function(BuildContext dialogContext) onSave) {
    final l10n = AppLocalizations.of(context);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: KaliColors.surface(mode),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('${l10n?.dialogEditTitle ?? 'Edit:'} $title', style: GoogleFonts.outfit(
        color: KaliColors.text(mode), fontWeight: FontWeight.bold,
      )),
      content: content,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n?.dialogCancel ?? 'Cancel', style: TextStyle(color: KaliColors.textSecondary(mode))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: KaliColors.primary(mode), foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => onSave(ctx),
          child: Text(l10n?.dialogSave ?? 'Save'),
        ),
      ],
    ));
  }

  void _showGoalEdit(BuildContext context, WidgetRef ref, AppLocalizations l10n, String currentGoal) {
    final mode = ref.read(dualModeProvider);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: KaliColors.surface(mode),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l10n.profileGoalEditTitle, style: GoogleFonts.outfit(
        color: KaliColors.text(mode), fontWeight: FontWeight.bold,
      )),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        _GoalOption(
          emoji: '🌿', label: l10n.profileGoalLoseWeightOption, subtitle: l10n.profileGoalLoseWeightSub,
          isSelected: currentGoal == 'perte_poids', mode: mode,
          onTap: () async {
            await ref.read(apiClientProvider).put('/user/profile', data: {'goal': 'perte_poids', 'mode': 'light'});
            if (ctx.mounted) Navigator.pop(ctx);
            ref.invalidate(userProfileProvider);
            ref.read(dualModeProvider.notifier).state = DualMode.light;
          },
        ),
        const SizedBox(height: 8),
        _GoalOption(
          emoji: '💪', label: l10n.profileGoalGainMuscleOption, subtitle: l10n.profileGoalGainMuscleSub,
          isSelected: currentGoal == 'prise_masse', mode: mode,
          onTap: () async {
            await ref.read(apiClientProvider).put('/user/profile', data: {'goal': 'prise_masse', 'mode': 'dark'});
            if (ctx.mounted) Navigator.pop(ctx);
            ref.invalidate(userProfileProvider);
            ref.read(dualModeProvider.notifier).state = DualMode.dark;
          },
        ),
        const SizedBox(height: 8),
        _GoalOption(
          emoji: '⚖️', label: l10n.profileGoalMaintainOption, subtitle: l10n.profileGoalMaintainSub,
          isSelected: currentGoal == 'maintien', mode: mode,
          onTap: () async {
            await ref.read(apiClientProvider).put('/user/profile', data: {'goal': 'maintien', 'mode': 'light'});
            if (ctx.mounted) Navigator.pop(ctx);
            ref.invalidate(userProfileProvider);
          },
        ),
      ]),
    ));
  }

  void _showAuthModal(BuildContext context, WidgetRef ref, DualMode mode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: KaliColors.background(mode),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AuthModal(mode: mode),
    );
  }
}

// ─── Goal Option Widget ───────────────────────────────────────────────────────
class _GoalOption extends StatelessWidget {
  final String emoji, label, subtitle;
  final bool isSelected;
  final DualMode mode;
  final VoidCallback onTap;
  const _GoalOption({required this.emoji, required this.label, required this.subtitle,
    required this.isSelected, required this.mode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? KaliColors.primary(mode).withOpacity(0.1) : KaliColors.background(mode),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? KaliColors.primary(mode) : KaliColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: GoogleFonts.outfit(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: isSelected ? KaliColors.primary(mode) : KaliColors.text(mode),
            )),
            Text(subtitle, style: TextStyle(fontSize: 11, color: KaliColors.textSecondary(mode))),
          ])),
          if (isSelected) Icon(Icons.check_circle, color: KaliColors.primary(mode), size: 18),
        ]),
      ),
    );
  }
}

// ─── Profile Helpers ──────────────────────────────────────────────────────────
class _ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final DualMode mode;
  const _ProfileSection({required this.title, required this.children, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title.toUpperCase(), style: GoogleFonts.outfit(
          fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1,
          color: KaliColors.textSecondary(mode),
        )),
      ),
      Container(
        decoration: BoxDecoration(
          color: KaliColors.surface(mode),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: KaliColors.border.withOpacity(0.5)),
        ),
        child: Column(children: children),
      ),
    ]);
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget? trailing;
  final bool isDestructive;
  final DualMode mode;
  final VoidCallback? onTap;

  const _ProfileTile({required this.icon, required this.title, required this.subtitle,
    required this.mode, this.trailing, this.isDestructive = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: (isDestructive ? Colors.red : KaliColors.primary(mode)).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isDestructive ? Colors.red : KaliColors.primary(mode), size: 18),
      ),
      title: Text(title, style: GoogleFonts.plusJakartaSans(
        color: isDestructive ? Colors.red : KaliColors.text(mode),
        fontWeight: FontWeight.w600, fontSize: 14,
      )),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: TextStyle(
        color: KaliColors.textSecondary(mode), fontSize: 12,
      )) : null,
      trailing: trailing ?? (onTap != null
        ? Icon(Icons.chevron_right, color: KaliColors.textSecondary(mode).withOpacity(0.4), size: 18)
        : null),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _Divider extends StatelessWidget {
  final DualMode mode;
  const _Divider({required this.mode});
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, indent: 16, endIndent: 16, color: KaliColors.border.withOpacity(0.4));
  }
}

class _RowTile extends StatelessWidget {
  final List<Widget> children;
  final DualMode mode;
  const _RowTile({required this.children, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Macros cibles', style: TextStyle(
          fontSize: 12, color: KaliColors.textSecondary(mode), fontWeight: FontWeight.w500,
        )),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: children),
      ]),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label, value;
  final Color color;
  final DualMode mode;
  const _MacroChip(this.label, this.value, this.color, this.mode);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Text(value, style: GoogleFonts.outfit(
          fontSize: 14, fontWeight: FontWeight.w700, color: color,
        )),
        Text(label, style: TextStyle(fontSize: 10, color: KaliColors.textSecondary(mode))),
      ]),
    ));
  }
}

// ─── Auth Modal ───────────────────────────────────────────────────────────────
class _AuthModal extends ConsumerStatefulWidget {
  final DualMode mode;
  const _AuthModal({required this.mode});
  @override
  ConsumerState<_AuthModal> createState() => _AuthModalState();
}

class _AuthModalState extends ConsumerState<_AuthModal> {
  bool isLogin = true;
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLoading = false, obscure = true;
  String? error;

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 24,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(
          width: 40, height: 4,
          decoration: BoxDecoration(color: KaliColors.border, borderRadius: BorderRadius.circular(2)),
        )),
        const SizedBox(height: 20),
        Text(
          isLogin ? '👋 Bon retour !' : '✨ Créer un compte',
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: KaliColors.text(mode)),
        ),
        const SizedBox(height: 20),
        _field('Email', emailCtrl, mode, TextInputType.emailAddress),
        const SizedBox(height: 12),
        TextField(
          controller: passCtrl,
          obscureText: obscure,
          style: TextStyle(color: KaliColors.text(mode)),
          decoration: InputDecoration(
            labelText: 'Mot de passe',
            labelStyle: TextStyle(color: KaliColors.textSecondary(mode)),
            fillColor: KaliColors.surface(mode), filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            suffixIcon: IconButton(
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: KaliColors.textSecondary(mode), size: 18),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
          ),
        ],
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: KaliColors.primary(mode), foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: isLoading ? null : _submit,
          child: isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(isLogin ? 'Se connecter' : 'S\'inscrire', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        TextButton(
          onPressed: () => setState(() { isLogin = !isLogin; error = null; }),
          child: Text(
            isLogin ? 'Pas de compte ? S\'inscrire' : 'Déjà un compte ? Se connecter',
            style: TextStyle(color: KaliColors.textSecondary(mode)),
          ),
        ),
        const SizedBox(height: 40),
      ]),
    );
  }

  Widget _field(String label, TextEditingController ctrl, DualMode mode, [TextInputType? type]) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      autofocus: true,
      style: TextStyle(color: KaliColors.text(mode)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: KaliColors.textSecondary(mode)),
        fillColor: KaliColors.surface(mode), filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() { isLoading = true; error = null; });
    try {
      if (isLogin) {
        await ref.read(authServiceProvider).login(emailCtrl.text.trim(), passCtrl.text);
      } else {
        await ref.read(authServiceProvider).register(emailCtrl.text.trim(), passCtrl.text);
      }
      if (mounted) {
        Navigator.pop(context);
        ref.refresh(userProvider);
        ref.refresh(userProfileProvider);
      }
    } catch (e) {
      setState(() => error = 'Identifiants incorrects. Réessayez.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}
