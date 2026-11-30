import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/widgets/portfolio_star.dart';

/// Formats the dates of an experience the same way on every screen, and the
/// same way as the form's end date field (for example "Oct 20, 2026").
String formatExperienceDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatShortDate(date);

/// "Ongoing" or "Ended" plus the end date, shown on the card and the
/// detail page.
String experienceStatus(BuildContext context, Experience experience) {
  final endedAt = experience.endedAt;
  return endedAt == null
      ? 'Ongoing'
      : 'Ended ${formatExperienceDate(context, endedAt)}';
}

/// One experience in the list: role, category, status and a short
/// description. Tapping it opens the details.
class ExperienceCard extends StatelessWidget {
  final Experience experience;
  final VoidCallback? onTap;

  const ExperienceCard({super.key, required this.experience, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      // Clips the InkWell's ripple to the card's rounded corners.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      experience.title,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const PortfolioStar(size: 22.0, flipped: true),
                ],
              ),
              const SizedBox(height: 6.0),
              Text(
                '${experience.categoryLabel.toUpperCase()} • '
                '${experienceStatus(context, experience)}',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 12.0),
              Text(
                experience.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
