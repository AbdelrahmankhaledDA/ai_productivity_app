import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/chat_message.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    this.animationIndex = 0,
  });

  final ChatMessage message;
  final int animationIndex;

  bool get _isUser => message.role == ChatRole.user;
  bool get _isTyping => message.id == '__typing__';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: _isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!_isUser) ...[
            _AvatarDot(isDark: isDark),
            const SizedBox(width: AppSizes.spacingSm),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: _isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.72,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spacingMd,
                    vertical: AppSizes.spacingMd - 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: _isUser
                        ? const LinearGradient(
                            colors: [
                              AppColors.electricBlue,
                              AppColors.neonAccent,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: _isUser
                        ? null
                        : isDark
                            ? AppColors.graphiteRich
                            : AppColors.snow,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(AppSizes.radiusLg),
                      topRight: const Radius.circular(AppSizes.radiusLg),
                      bottomLeft: Radius.circular(
                          _isUser ? AppSizes.radiusLg : AppSizes.radiusSm),
                      bottomRight: Radius.circular(
                          _isUser ? AppSizes.radiusSm : AppSizes.radiusLg),
                    ),
                    border: _isUser
                        ? null
                        : Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight,
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: _isUser
                            ? AppColors.electricBlue.withValues(alpha: 0.25)
                            : AppColors.obsidian.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: _isTyping
                      ? const _TypingIndicator()
                      : Text(
                          message.content,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _isUser
                                ? AppColors.snow
                                : theme.colorScheme.onSurface,
                            height: 1.45,
                          ),
                        ),
                ),
                const SizedBox(height: 3),
                Text(
                  DateFormat('h:mm a').format(message.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          if (_isUser) const SizedBox(width: AppSizes.spacingSm),
        ],
      ),
    )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: animationIndex * 40),
          duration: 320.ms,
        )
        .slideY(begin: 0.15, end: 0, curve: Curves.easeOut);
  }
}

class _AvatarDot extends StatelessWidget {
  const _AvatarDot({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColors.electricBlue, AppColors.neonAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.electricBlue.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        size: 14,
        color: AppColors.snow,
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.stone,
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .scaleXY(
                begin: 0.6,
                end: 1.0,
                delay: Duration(milliseconds: i * 150),
                duration: 500.ms,
                curve: Curves.easeInOut,
              )
              .then()
              .scaleXY(
                begin: 1.0,
                end: 0.6,
                duration: 500.ms,
                curve: Curves.easeInOut,
              );
        }),
      ),
    );
  }
}
