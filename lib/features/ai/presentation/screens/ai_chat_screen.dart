import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/ai_provider_enum.dart';
import '../../domain/entities/chat_message.dart';
import '../controllers/ai_chat_controller.dart';
import '../providers/ai_providers.dart';
import '../widgets/chat_bubble.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final messages = ref.watch(aiChatProvider);
    final activeProvider = ref.watch(activeAiProviderProvider);

    ref.listen(aiChatProvider, (_, _) => _scrollToBottom());

    return Scaffold(
      backgroundColor: isDark ? AppColors.obsidian : AppColors.pearl,
      body: Stack(
        children: [
          _ProviderGlow(provider: activeProvider, isDark: isDark),
          SafeArea(
            child: Column(
              children: [
                _AppBar(
                  activeProvider: activeProvider,
                  onToggleProvider: () =>
                      ref.read(activeAiProviderProvider.notifier).toggle(),
                  onClear: () =>
                      ref.read(aiChatProvider.notifier).clearHistory(),
                ).animate().fadeIn(duration: 350.ms),
                Expanded(
                  child: messages.isEmpty
                      ? _EmptyState(provider: activeProvider)
                            .animate()
                            .fadeIn(duration: 500.ms)
                            .scale(begin: const Offset(0.92, 0.92))
                      : _MessageList(
                          messages: messages,
                          scrollController: _scrollController,
                        ),
                ),
                _InputBar(
                  controller: _inputController,
                  isSending: _isSending,
                  onSend: _sendMessage,
                ).animate().slideY(
                  begin: 0.2,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isSending) return;

    _inputController.clear();
    setState(() => _isSending = true);

    await ref.read(aiChatProvider.notifier).sendMessage(text);

    if (mounted) setState(() => _isSending = false);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: 300.ms,
          curve: Curves.easeOut,
        );
      }
    });
  }
}

class _ProviderGlow extends StatelessWidget {
  const _ProviderGlow({required this.provider, required this.isDark});

  final AiProvider provider;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (!isDark) return const SizedBox.shrink();

    final glowColor = provider == AiProvider.gemini
        ? AppColors.electricBlue
        : AppColors.neonGlow;

    return Positioned(
      top: -80,
      left: -60,
      child: AnimatedContainer(
        duration: 600.ms,
        width: 280,
        height: 280,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [glowColor.withValues(alpha: 0.12), Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar({
    required this.activeProvider,
    required this.onToggleProvider,
    required this.onClear,
  });

  final AiProvider activeProvider;
  final VoidCallback onToggleProvider;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isGemini = activeProvider == AiProvider.gemini;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spacingMd,
        AppSizes.spacingSm,
        AppSizes.spacingMd,
        AppSizes.spacingSm,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.obsidianDeep.withValues(alpha: 0.8)
            : AppColors.snow.withValues(alpha: 0.9),
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.electricBlue, AppColors.neonAccent],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: AppColors.snow,
            ),
          ),
          const SizedBox(width: AppSizes.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Assistant', style: theme.textTheme.titleMedium),
                Text(
                  activeProvider.displayName,
                  style: TextStyle(
                    fontSize: 11,
                    color: isGemini
                        ? AppColors.electricBlue
                        : AppColors.neonGlow,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          _ProviderToggle(isGemini: isGemini, onToggle: onToggleProvider),
          const SizedBox(width: AppSizes.spacingSm),
          IconButton(
            icon: Icon(
              Icons.delete_sweep_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: AppSizes.iconSm,
            ),
            onPressed: onClear,
            tooltip: 'Clear history',
          ),
        ],
      ),
    );
  }
}

class _ProviderToggle extends StatelessWidget {
  const _ProviderToggle({required this.isGemini, required this.onToggle});

  final bool isGemini;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final color = isGemini ? AppColors.electricBlue : AppColors.neonGlow;
    final label = isGemini ? 'Gemini' : 'GPT';

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacingMd,
          vertical: AppSizes.spacingXs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isGemini ? Icons.diamond_rounded : Icons.bolt_rounded,
              size: 13,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.messages, required this.scrollController});

  final List<ChatMessage> messages;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spacingMd,
        AppSizes.spacingMd,
        AppSizes.spacingMd,
        AppSizes.spacingMd,
      ),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.spacingMd),
          child: ChatBubble(message: message, animationIndex: index),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.provider});

  final AiProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGemini = provider == AiProvider.gemini;
    final color = isGemini ? AppColors.electricBlue : AppColors.neonGlow;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.15),
                        color.withValues(alpha: 0.05),
                      ],
                    ),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 32,
                    color: color,
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(begin: 0.95, end: 1.05, duration: 2000.ms),
            const SizedBox(height: AppSizes.spacingLg),
            Text('Ask me anything', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSizes.spacingSm),
            Text(
              'Powered by ${provider.displayName}',
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSizes.spacingXs),
            Text(
              'Split tasks, get suggestions, or just chat.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.spacingMd,
        AppSizes.spacingSm,
        AppSizes.spacingMd,
        AppSizes.spacingSm + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.obsidianDeep.withValues(alpha: 0.9)
            : AppColors.snow,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 4,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Message AI assistant…',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spacingMd,
                  vertical: AppSizes.spacingSm + 2,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  borderSide: const BorderSide(
                    color: AppColors.electricBlue,
                    width: 1.5,
                  ),
                ),
                filled: true,
                fillColor: isDark ? AppColors.graphiteRich : AppColors.mist,
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: AppSizes.spacingSm),
          _SendButton(isSending: isSending, onTap: onSend),
        ],
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.isSending, required this.onTap});

  final bool isSending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSending ? null : onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSending
              ? null
              : const LinearGradient(
                  colors: [AppColors.electricBlue, AppColors.neonAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: isSending ? AppColors.slateMuted : null,
          boxShadow: isSending
              ? null
              : [
                  BoxShadow(
                    color: AppColors.electricBlue.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: isSending
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.snow,
                ),
              )
            : const Icon(
                Icons.arrow_upward_rounded,
                color: AppColors.snow,
                size: 20,
              ),
      ),
    );
  }
}
