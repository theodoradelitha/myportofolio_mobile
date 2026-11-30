import 'package:material_ui/material_ui.dart';

/// Shown by a list page when its request failed, with a Retry button.
class LoadErrorView extends StatelessWidget {
  /// What failed, for example "Failed to load projects".
  final String title;

  /// A user-facing explanation, never a raw response body.
  final String message;
  final VoidCallback onRetry;

  const LoadErrorView({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 48.0, color: colorScheme.error),
            const SizedBox(height: 12.0),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8.0),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16.0),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// An empty-list message that can still be pulled to refresh.
///
/// A plain Center can't be scrolled, so pull-to-refresh would never
/// trigger. AlwaysScrollableScrollPhysics lets it scroll (and refresh) even
/// though the content fits on screen.
class RefreshableEmptyView extends StatelessWidget {
  final String message;
  final RefreshCallback onRefresh;

  const RefreshableEmptyView({
    super.key,
    required this.message,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: Center(child: Text(message)),
          ),
        ),
      ),
    );
  }
}
