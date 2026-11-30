import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_colors.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/experience_card.dart';
import 'package:myportofolio_mobile/widgets/network_image_banner.dart';
import 'package:provider/provider.dart';

/// Shows every field of one experience from the API.
///
/// A logged-in user also gets a Delete action. After a successful delete the
/// page pops with `true`, so the list knows to reload.
class ExperienceDetailPage extends StatefulWidget {
  final Experience experience;

  const ExperienceDetailPage({super.key, required this.experience});

  @override
  State<ExperienceDetailPage> createState() => _ExperienceDetailPageState();
}

class _ExperienceDetailPageState extends State<ExperienceDetailPage> {
  bool _isDeleting = false;

  Future<bool> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete experience?'),
        content: Text(
          '"${widget.experience.title}" will be removed from my portfolio. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.maroonWineRed,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _delete() async {
    final id = widget.experience.id;
    if (_isDeleting || id == null) return;
    if (!await _confirmDelete() || !mounted) return;

    final apiClient = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isDeleting = true);
    final deleted = await runAuthenticated(context, (token) async {
      await apiClient.deleteExperience(id, token: token);
      return true;
    }, forbiddenMessage: 'Only the portfolio owner can delete experiences.');
    if (!mounted) return;
    setState(() => _isDeleting = false);
    if (deleted != true) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Experience deleted.')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final experience = widget.experience;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // watch, so the Delete action appears or disappears with the session.
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final startedAt = experience.startedAt;

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        actions: [
          if (isLoggedIn)
            _isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: SizedBox.square(
                      dimension: 20.0,
                      child: CircularProgressIndicator(strokeWidth: 2.0),
                    ),
                  )
                : IconButton(
                    tooltip: 'Delete experience',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _delete,
                  ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (experience.hasThumbnail) ...[
                  NetworkImageBanner(
                    url: experience.thumbnail,
                    semanticLabel: 'Experience thumbnail',
                  ),
                  const SizedBox(height: 16.0),
                ],
                Text(experience.title, style: textTheme.displaySmall),
                const SizedBox(height: 8.0),
                Wrap(
                  spacing: 6.0,
                  runSpacing: 6.0,
                  children: [
                    Chip(label: Text(experience.categoryLabel)),
                    Chip(label: Text(experienceStatus(context, experience))),
                  ],
                ),
                const SizedBox(height: 16.0),
                _Section(
                  title: 'Description',
                  child: Text(
                    experience.description,
                    style: textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
                _Section(
                  title: 'Dates',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Detail(
                        label: 'Added',
                        value: startedAt == null
                            ? '-'
                            : formatExperienceDate(context, startedAt),
                      ),
                      _Detail(
                        label: 'End date',
                        value: experience.endedAt == null
                            ? 'Ongoing'
                            : formatExperienceDate(
                                context,
                                experience.endedAt!,
                              ),
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: 'Thumbnail URL',
                  // Selectable so the link can be copied into a browser.
                  child: experience.hasThumbnail
                      ? SelectableText(
                          experience.thumbnail,
                          style: TextStyle(color: colorScheme.tertiary),
                        )
                      : Text(
                          'No thumbnail provided.',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.displaySmall?.copyWith(fontSize: 22.0)),
          const SizedBox(height: 8.0),
          child,
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final String label;
  final String value;

  const _Detail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
