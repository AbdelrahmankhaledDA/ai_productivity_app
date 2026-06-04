import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aiproductivityapp/features/auth/presentation/providers/auth_providers.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../ai/presentation/screens/ai_chat_screen.dart';
import '../../../notes/presentation/screens/notes_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../tasks/presentation/screens/tasks_screen.dart';
import '../controllers/auth_controller.dart';
import '../utils/auth_ui_helpers.dart';
import 'login_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final user = ref.watch(authProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (!context.mounted) {
                return;
              }
              Navigator.of(context).pushAndRemoveUntil(
                fadeRoute(const LoginScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.homeGreeting,
              style: Theme.of(context).textTheme.headlineSmall,
            ).animate().fadeIn().slideX(begin: -0.05, end: 0),
            if (user?.name != null) ...[
              const SizedBox(height: AppSizes.spacingSm),
              Text(
                user!.name!,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ).animate().fadeIn(delay: 120.ms),
            ],
            const SizedBox(height: AppSizes.spacingXl),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: AppSizes.spacingMd,
                crossAxisSpacing: AppSizes.spacingMd,
                children: [
                  _HomeTile(
                    icon: Icons.check_circle_outline,
                    label: l10n.tasks,
                    color: colorScheme.primary,
                    onTap: () => _open(context, const TasksScreen()),
                  ),
                  _HomeTile(
                    icon: Icons.note_alt_outlined,
                    label: l10n.notes,
                    color: colorScheme.secondary,
                    onTap: () => _open(context, const NotesScreen()),
                  ),
                  _HomeTile(
                    icon: Icons.auto_awesome,
                    label: l10n.aiAssistant,
                    color: colorScheme.tertiary,
                    onTap: () => _open(context, const AiChatScreen()),
                  ),
                  _HomeTile(
                    icon: Icons.person_outline,
                    label: l10n.profile,
                    color: colorScheme.onSurfaceVariant,
                    onTap: () => _open(context, const ProfileScreen()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(fadeRoute(page));
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spacingMd),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: AppSizes.spacingSm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
