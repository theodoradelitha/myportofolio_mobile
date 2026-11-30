import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail_page.dart';
import 'package:myportofolio_mobile/screens/experience_form_page.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/experience_card.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/load_states.dart';
import 'package:provider/provider.dart';

/// Lists the experiences from the Django API. Anyone can view it.
class ExperienceListPage extends StatefulWidget {
  const ExperienceListPage({super.key});

  @override
  State<ExperienceListPage> createState() => _ExperienceListPageState();
}

class _ExperienceListPageState extends State<ExperienceListPage> {
  // Created in initState, not in build: build runs again on every rebuild,
  // and each run would send a new request.
  late Future<List<Experience>> _experiencesFuture;

  @override
  void initState() {
    super.initState();
    _experiencesFuture = context.read<ApiClient>().getExperiences();
  }

  /// Starts a new request. Returning its Future lets RefreshIndicator keep
  /// its spinner until the list has loaded.
  Future<void> _reload() async {
    final future = context.read<ApiClient>().getExperiences();
    setState(() {
      _experiencesFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // The FutureBuilder already shows the error; the pull gesture only
      // needs to know the request finished.
    }
  }

  Future<void> _openForm() async {
    final navigator = Navigator.of(context);
    if (!await ensureLoggedIn(context)) return;

    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => const ExperienceFormPage()),
    );
    // Show experiences that were added while the form was open.
    if (mounted) _reload();
  }

  Future<void> _openDetail(Experience experience) async {
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExperienceDetailPage(experience: experience),
      ),
    );
    // The detail page pops with true after deleting the experience.
    if (deleted == true && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Experience')),
      drawer: const LeftDrawer(current: DrawerDestination.experiences),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add Experience'),
      ),
      body: FutureBuilder<List<Experience>>(
        future: _experiencesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            return LoadErrorView(
              title: 'Failed to load experiences',
              message: error is ApiException
                  ? error.message
                  : 'Something went wrong while loading experiences.',
              onRetry: _reload,
            );
          }

          final experiences = snapshot.data ?? const <Experience>[];
          if (experiences.isEmpty) {
            return RefreshableEmptyView(
              message: 'No experiences found.',
              onRefresh: _reload,
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              // Bottom padding keeps the last card clear of the FAB.
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 88.0),
              itemCount: experiences.length,
              itemBuilder: (context, index) {
                final experience = experiences[index];
                return ExperienceCard(
                  experience: experience,
                  onTap: () => _openDetail(experience),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
