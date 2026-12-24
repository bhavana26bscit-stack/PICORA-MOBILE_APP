import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import 'picora_empty_state.dart';

/// Standardized error view with retry affordance.
class PicoraErrorView extends StatelessWidget {
  const PicoraErrorView({
    required this.message,
    this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return PicoraEmptyState(
      icon: Icons.error_outline_rounded,
      title: 'Something went wrong',
      message: message,
      actionLabel: onRetry != null ? AppStrings.retry : null,
      actionIcon: Icons.refresh_rounded,
      onAction: onRetry,
    );
  }
}

/// Centered subtle loading spinner for async states.
class PicoraLoadingView extends StatelessWidget {
  const PicoraLoadingView({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.6),
          ),
          if (label != null) ...[
            const SizedBox(height: 12),
            Text(label!, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
