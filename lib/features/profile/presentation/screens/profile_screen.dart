import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_providers.dart';
import '../../../../core/localization/locale_providers.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authProvider);
    final profileAsync = ref.watch(profileProvider);
    final user = authState.asData?.value;

    final displayName =
        profileAsync.asData?.value?.displayName ??
        user?.name ??
        user?.email.split('@').first ??
        'User';
    final email = user?.email ?? '';

    return Scaffold(
      backgroundColor: isDark ? AppColors.obsidian : AppColors.pearl,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spacingMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSizes.spacingLg),
                    _ProfileHeader(
                          displayName: displayName,
                          email: email,
                          isDark: isDark,
                        )
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideY(
                          begin: -0.1,
                          end: 0,
                          duration: 400.ms,
                          curve: Curves.easeOut,
                        ),
                    const SizedBox(height: AppSizes.spacingXl),
                    _SectionLabel(
                      label: 'Appearance',
                      isDark: isDark,
                    ).animate().fadeIn(delay: 60.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingSm),
                    _AppearanceSection(
                      isDark: isDark,
                    ).animate().fadeIn(delay: 80.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingMd),
                    _SectionLabel(
                      label: 'Language',
                      isDark: isDark,
                    ).animate().fadeIn(delay: 120.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingSm),
                    _LanguageSection(
                      isDark: isDark,
                    ).animate().fadeIn(delay: 140.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingMd),
                    _SectionLabel(
                      label: 'Account',
                      isDark: isDark,
                    ).animate().fadeIn(delay: 180.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingSm),
                    _AccountSection(
                      isDark: isDark,
                      displayName: displayName,
                    ).animate().fadeIn(delay: 200.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingMd),
                    _SectionLabel(
                      label: 'Session',
                      isDark: isDark,
                    ).animate().fadeIn(delay: 240.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingSm),
                    _SessionSection(
                      isDark: isDark,
                    ).animate().fadeIn(delay: 260.ms, duration: 350.ms),
                    const SizedBox(height: AppSizes.spacingXl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.displayName,
    required this.email,
    required this.isDark,
  });

  final String displayName;
  final String email;
  final bool isDark;

  String get _initials {
    final parts = displayName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [AppColors.neonAccent, AppColors.electricBlue]
                  : [AppColors.electricBlue, AppColors.electricBlueLight],
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? AppColors.neonAccent : AppColors.electricBlue)
                    .withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _initials,
              style: TextStyle(
                color: AppColors.snow,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spacingMd),
        Text(
          displayName,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: TextStyle(
            fontSize: 14,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.isDark});

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.4,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.isDark, required this.child});

  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.graphiteRich : AppColors.snow,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final current = themeModeAsync.asData?.value ?? ThemeMode.system;

    return _SettingsCard(
      isDark: isDark,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IconBadge(
                  icon: Icons.palette_outlined,
                  color: const Color(0xFF8B5CF6),
                  isDark: isDark,
                ),
                const SizedBox(width: AppSizes.spacingMd),
                Text(
                  'Theme',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spacingMd),
            Row(
              children: ThemeMode.values.map((mode) {
                final label = switch (mode) {
                  ThemeMode.light => 'Light',
                  ThemeMode.dark => 'Dark',
                  ThemeMode.system => 'System',
                };
                final isSelected = current == mode;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _ThemeChip(
                      label: label,
                      isSelected: isSelected,
                      isDark: isDark,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(mode),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? AppColors.neonAccent : AppColors.electricBlue;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withOpacity(isDark ? 0.18 : 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isSelected
                ? accent.withOpacity(0.7)
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected
                  ? accent
                  : (isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSection extends ConsumerWidget {
  const _LanguageSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeAsync = ref.watch(localeProvider);
    final currentLocale = localeAsync.asData?.value ?? AppLocalizations.english;
    final isArabic =
        currentLocale.languageCode == AppLocalizations.arabic.languageCode;

    return _SettingsCard(
      isDark: isDark,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacingMd),
        child: Row(
          children: [
            _IconBadge(
              icon: Icons.language_outlined,
              color: const Color(0xFF10B981),
              isDark: isDark,
            ),
            const SizedBox(width: AppSizes.spacingMd),
            Expanded(
              child: Text(
                'Language',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            _LanguageToggle(
              isArabic: isArabic,
              isDark: isDark,
              onToggle: () =>
                  ref.read(localeProvider.notifier).toggleLanguage(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({
    required this.isArabic,
    required this.isDark,
    required this.onToggle,
  });

  final bool isArabic;
  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? AppColors.neonAccent : AppColors.electricBlue;

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slateMuted : AppColors.mist,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LangChip(
              label: 'EN',
              isActive: !isArabic,
              accent: accent,
              isDark: isDark,
            ),
            const SizedBox(width: 4),
            _LangChip(
              label: 'AR',
              isActive: isArabic,
              accent: accent,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.isActive,
    required this.accent,
    required this.isDark,
  });

  final String label;
  final bool isActive;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isActive
            ? accent.withOpacity(isDark ? 0.2 : 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
          color: isActive
              ? accent
              : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
        ),
      ),
    );
  }
}

class _AccountSection extends ConsumerWidget {
  const _AccountSection({required this.isDark, required this.displayName});

  final bool isDark;
  final String displayName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsCard(
      isDark: isDark,
      child: _SettingsTile(
        icon: Icons.edit_outlined,
        iconColor: const Color(0xFFF59E0B),
        label: 'Edit Display Name',
        isDark: isDark,
        onTap: () => _showEditNameSheet(context, ref, displayName),
      ),
    );
  }

  void _showEditNameSheet(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditNameSheet(
        currentName: currentName,
        isDark: isDark,
        onSave: (name) {
          ref.read(profileProvider.notifier).updateDisplayName(name);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

class _SessionSection extends ConsumerWidget {
  const _SessionSection({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsCard(
      isDark: isDark,
      child: _SettingsTile(
        icon: Icons.logout_rounded,
        iconColor: AppColors.error,
        label: 'Sign Out',
        labelColor: AppColors.error,
        isDark: isDark,
        showChevron: false,
        onTap: () async {
          final confirm = await _confirmSignOut(context, isDark);
          if (confirm == true && context.mounted) {
            ref.read(authProvider.notifier).signOut();
          }
        },
      ),
    );
  }

  Future<bool?> _confirmSignOut(BuildContext context, bool isDark) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.graphiteRich : AppColors.snow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        title: Text(
          'Sign Out',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: TextStyle(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Sign Out',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.isDark,
    required this.onTap,
    this.labelColor,
    this.showChevron = true,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isDark;
  final VoidCallback onTap;
  final Color? labelColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final textColor =
        labelColor ??
        (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacingMd),
        child: Row(
          children: [
            _IconBadge(icon: icon, color: iconColor, isDark: isDark),
            const SizedBox(width: AppSizes.spacingMd),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: AppSizes.iconSm,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
          ],
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Icon(icon, color: color, size: AppSizes.iconSm),
    );
  }
}

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet({
    required this.currentName,
    required this.isDark,
    required this.onSave,
  });

  final String currentName;
  final bool isDark;
  final void Function(String) onSave;

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = widget.isDark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.spacingMd,
        AppSizes.spacingLg,
        AppSizes.spacingMd,
        AppSizes.spacingLg + bottomInset,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.graphiteRich : AppColors.snow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingLg),
          Text(
            'Edit Display Name',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: AppSizes.spacingMd),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: TextStyle(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
            decoration: InputDecoration(
              hintText: 'Your display name',
              hintStyle: TextStyle(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
              filled: true,
              fillColor: isDark ? AppColors.slateMuted : AppColors.mist,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacingMd,
                vertical: AppSizes.spacingMd,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingMd),
          FilledButton(
            onPressed: () {
              final name = _controller.text.trim();
              if (name.isNotEmpty) widget.onSave(name);
            },
            style: FilledButton.styleFrom(
              backgroundColor: isDark
                  ? AppColors.neonAccent
                  : AppColors.electricBlue,
              foregroundColor: AppColors.snow,
              padding: const EdgeInsets.symmetric(vertical: AppSizes.spacingMd),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
            ),
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
