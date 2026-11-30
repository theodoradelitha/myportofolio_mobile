import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_data.dart';
import 'package:myportofolio_mobile/screens/experience_list_page.dart';
import 'package:myportofolio_mobile/widgets/portfolio_star.dart';

class AboutSheet extends StatelessWidget {
  final String name;

  const AboutSheet({super.key, required this.name});

  void _openExperience(BuildContext context) {
    // Close the sheet first, so Back from the list returns to home.
    final navigator = Navigator.of(context)..pop();
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const ExperienceListPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
        children: [
          Text(
            name,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            PortfolioData.roles.join(' • '),
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const Divider(height: 32.0),
          Text('Experience', style: textTheme.titleLarge),
          // The experiences live in Django now, so the sheet links to the
          // list page instead of loading them a second time here.
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const PortfolioStar(size: 22.0),
            title: const Text('See my experience'),
            subtitle: const Text('Roles and activities from my portfolio'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openExperience(context),
          ),
        ],
      ),
    );
  }
}
