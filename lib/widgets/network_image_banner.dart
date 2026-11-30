import 'package:material_ui/material_ui.dart';

/// A 16:9 image loaded from [url], with a spinner while loading and a
/// placeholder icon when the link is broken.
class NetworkImageBanner extends StatelessWidget {
  final String url;
  final String semanticLabel;

  const NetworkImageBanner({
    super.key,
    required this.url,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.0),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          semanticLabel: semanticLabel,
          // On Flutter Web, images from another origin need CORS headers,
          // which runserver's static files and many image hosts don't send.
          // Falling back to an HTML <img> element shows them anyway. Other
          // platforms ignore this setting.
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(child: CircularProgressIndicator()),
          // A broken link or blocked image shows a placeholder instead of
          // Flutter's error widget.
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: Center(
              child: Icon(
                Icons.broken_image_outlined,
                size: 48.0,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
