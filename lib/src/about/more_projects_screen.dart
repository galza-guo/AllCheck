import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';
import 'external_links.dart';
import 'public_project_catalog.dart';

typedef ProjectCatalogLoader = Future<List<PublicProject>> Function();

class MoreProjectsScreen extends StatelessWidget {
  const MoreProjectsScreen({
    super.key,
    this.catalogLoader = PublicProjectCatalog.load,
    this.linkOpener = launchExternalLink,
  });

  final ProjectCatalogLoader catalogLoader;
  final LinkOpener linkOpener;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AllCheckAppBar(title: Text(l10n.moreProjectsTitle)),
      body: SafeArea(
        child: AppContentFrame(
          child: FutureBuilder<List<PublicProject>>(
            future: catalogLoader(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SizedBox.shrink();
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final projects = snapshot.data!
                  .where((project) => project.id != currentProjectCatalogId)
                  .toList(growable: false);

              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.gutter,
                  AppLayout.space12,
                  AppLayout.gutter,
                  AppLayout.space32,
                ),
                children: [
                  AppSurfaceCard(
                    child: Column(
                      children: [
                        for (
                          var index = 0;
                          index < projects.length;
                          index++
                        ) ...[
                          _ProjectRow(
                            project: projects[index],
                            linkOpener: linkOpener,
                          ),
                          if (index != projects.length - 1)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start:
                                    AppLayout.headerHitTarget +
                                    AppLayout.space12,
                              ),
                              child: Divider(
                                height: 1,
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project, required this.linkOpener});

  final PublicProject project;
  final LinkOpener linkOpener;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final name = project.localizedName(locale);
    final tagline = project.localizedTagline(locale);
    final platforms = project.platformLabels.join(' · ');
    final iconAlt = project.localizedIconAlt(locale);
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label:
          '$iconAlt. $name. $tagline. $platforms. '
          '${l10n.moreProjectsOpenProject}.',
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey<String>('more-project-${project.id}'),
          onTap: () =>
              linkOpener(project.destinationFor(defaultTargetPlatform)),
          borderRadius: BorderRadius.circular(AppLayout.compactRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppLayout.space12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProjectIcon(
                  assetPath: project.icon.assetPathFor(theme.brightness),
                ),
                const SizedBox(width: AppLayout.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppLayout.space8),
                      Text(tagline, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: AppLayout.space8),
                      Text(
                        platforms,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.68,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppLayout.space8),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(
                    Icons.open_in_new,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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

class _ProjectIcon extends StatelessWidget {
  const _ProjectIcon({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: AppLayout.headerHitTarget,
      height: AppLayout.headerHitTarget,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppLayout.compactRadius),
      ),
      child: Image.asset(assetPath, fit: BoxFit.contain),
    );
  }
}
