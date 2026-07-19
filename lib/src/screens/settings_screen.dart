import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../about/app_metadata.dart';
import '../about/external_links.dart';
import '../about/more_projects_screen.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../models/app_settings.dart';
import '../state/app_state.dart';
import '../sync/checklist_sync_coordinator.dart';
import '../sync/cloud_checklist_store.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';

enum SettingsScreenResult { replayOnboarding }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.appMetadataProvider = const PackageInfoAppMetadataProvider(),
    this.linkOpener = launchExternalLink,
  });

  final AppMetadataProvider appMetadataProvider;
  final LinkOpener linkOpener;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final Future<AppMetadata> _metadataFuture = widget.appMetadataProvider
      .load();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: const AllCheckAppBar(),
      body: SafeArea(
        child: AppContentFrame(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.gutter,
              AppLayout.space12,
              AppLayout.gutter,
              AppLayout.space32,
            ),
            children: [
              FutureBuilder<AppMetadata>(
                future: _metadataFuture,
                builder: (context, snapshot) {
                  return _SettingsHeader(
                    versionLabel: snapshot.data?.versionLabel,
                  );
                },
              ),
              const SizedBox(height: AppLayout.space24),
              _SettingsCard(
                title: l10n.settingsICloud,
                children: [
                  _SettingsValueRow(
                    key: const ValueKey<String>('settings-icloud-row'),
                    title: l10n.settingsICloudSync,
                    value: _syncStatusLabel(l10n, state),
                    onTap: state.syncNow,
                  ),
                ],
              ),
              const SizedBox(height: AppLayout.space24),
              _SettingsCard(
                title: l10n.settingsPreferences,
                children: [
                  _SettingsValueRow(
                    key: const ValueKey<String>('settings-language-row'),
                    title: l10n.settingsLanguage,
                    value: _languageLabel(l10n, state.localeMode),
                    onTap: () => _showLanguageSheet(context, state),
                  ),
                  const SizedBox(height: AppLayout.space12),
                  _SettingsValueRow(
                    key: const ValueKey<String>('settings-reset-row'),
                    title: l10n.settingsResetBehavior,
                    value: _resetModeLabel(l10n, state.hiddenResetMode),
                    onTap: () => _showResetModeSheet(context, state),
                  ),
                ],
              ),
              const SizedBox(height: AppLayout.space24),
              _SettingsCard(
                title: l10n.settingsAbout,
                children: [
                  _SettingsActionRow(
                    key: const ValueKey<String>('settings-privacy-row'),
                    title: l10n.settingsPrivacyPolicy,
                    onTap: () => _openPrivacyPolicy(context),
                  ),
                  const SizedBox(height: AppLayout.space12),
                  _SettingsActionRow(
                    key: const ValueKey<String>('settings-support-row'),
                    title: l10n.settingsSupport,
                    onTap: () => _openSupport(context),
                  ),
                  const SizedBox(height: AppLayout.space12),
                  _SettingsActionRow(
                    key: const ValueKey<String>('settings-more-projects-row'),
                    title: l10n.settingsMoreProjects,
                    onTap: () => _openMoreProjects(context),
                  ),
                  const SizedBox(height: AppLayout.space12),
                  _SettingsActionRow(
                    key: const ValueKey<String>('settings-replay-row'),
                    title: l10n.settingsReplayOnboarding,
                    onTap: () => _confirmReplayOnboarding(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showLanguageSheet(BuildContext context, AppState state) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: AppSheetFrame(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ChoiceTile(
                  label: _languageLabel(l10n, AppLocaleMode.system),
                  selected: state.localeMode == AppLocaleMode.system,
                  onTap: () async {
                    await state.setLocaleMode(AppLocaleMode.system);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
                _ChoiceTile(
                  label: _languageLabel(l10n, AppLocaleMode.english),
                  selected: state.localeMode == AppLocaleMode.english,
                  onTap: () async {
                    await state.setLocaleMode(AppLocaleMode.english);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
                _ChoiceTile(
                  label: _languageLabel(l10n, AppLocaleMode.chinese),
                  selected: state.localeMode == AppLocaleMode.chinese,
                  onTap: () async {
                    await state.setLocaleMode(AppLocaleMode.chinese);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
                _ChoiceTile(
                  label: _languageLabel(l10n, AppLocaleMode.japanese),
                  selected: state.localeMode == AppLocaleMode.japanese,
                  onTap: () async {
                    await state.setLocaleMode(AppLocaleMode.japanese);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
                _ChoiceTile(
                  label: _languageLabel(l10n, AppLocaleMode.korean),
                  selected: state.localeMode == AppLocaleMode.korean,
                  onTap: () async {
                    await state.setLocaleMode(AppLocaleMode.korean);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showResetModeSheet(BuildContext context, AppState state) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: AppSheetFrame(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ChoiceTile(
                  label: _resetModeLabel(l10n, HiddenResetMode.auto),
                  selected: state.hiddenResetMode == HiddenResetMode.auto,
                  onTap: () async {
                    await state.setHiddenResetMode(HiddenResetMode.auto);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
                _ChoiceTile(
                  label: _resetModeLabel(l10n, HiddenResetMode.shake),
                  selected: state.hiddenResetMode == HiddenResetMode.shake,
                  onTap: () async {
                    await state.setHiddenResetMode(HiddenResetMode.shake);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
                _ChoiceTile(
                  label: _resetModeLabel(l10n, HiddenResetMode.longPress),
                  selected: state.hiddenResetMode == HiddenResetMode.longPress,
                  onTap: () async {
                    await state.setHiddenResetMode(HiddenResetMode.longPress);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmReplayOnboarding(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.settingsReplayOnboardingQuestion),
          content: Text(l10n.settingsReplayOnboardingBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.settingsReplay),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    Navigator.of(context).pop(SettingsScreenResult.replayOnboarding);
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    await widget.linkOpener(privacyPolicyUri);
  }

  Future<void> _openSupport(BuildContext context) async {
    await widget.linkOpener(supportUri);
  }

  Future<void> _openMoreProjects(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MoreProjectsScreen(linkOpener: widget.linkOpener),
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, AppLocaleMode mode) {
    return switch (mode) {
      AppLocaleMode.system => l10n.settingsLanguageSystem,
      AppLocaleMode.english => l10n.settingsLanguageEnglish,
      AppLocaleMode.chinese => l10n.settingsLanguageChinese,
      AppLocaleMode.japanese => l10n.settingsLanguageJapanese,
      AppLocaleMode.korean => l10n.settingsLanguageKorean,
    };
  }

  String _resetModeLabel(AppLocalizations l10n, HiddenResetMode mode) {
    return switch (mode) {
      HiddenResetMode.auto => l10n.settingsResetBehaviorAutomatic,
      HiddenResetMode.shake => l10n.settingsResetBehaviorShake,
      HiddenResetMode.longPress => l10n.settingsResetBehaviorLongPress,
    };
  }

  String _syncStatusLabel(AppLocalizations l10n, AppState state) {
    return switch (state.syncState) {
      ChecklistSyncState.idle => l10n.settingsICloudWaiting,
      ChecklistSyncState.syncing => l10n.settingsICloudSyncing,
      ChecklistSyncState.synced => l10n.settingsICloudUpToDate,
      ChecklistSyncState.error => l10n.settingsICloudTryAgain,
      ChecklistSyncState.unavailable => switch (state.cloudAccountStatus) {
        CloudAccountStatus.noAccount => l10n.settingsICloudSignIn,
        CloudAccountStatus.restricted => l10n.settingsICloudRestricted,
        CloudAccountStatus.temporarilyUnavailable =>
          l10n.settingsICloudTemporarilyUnavailable,
        CloudAccountStatus.unsupported => l10n.settingsICloudUnsupported,
        _ => l10n.settingsICloudUnavailable,
      },
    };
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.versionLabel});

  final String? versionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        key: const ValueKey<String>('settings-header'),
        children: [
          Image.asset(
            'assets/branding/allset_wordmark.png',
            key: const ValueKey<String>('settings-header-icon'),
            width: 236,
            height: 76,
            fit: BoxFit.contain,
          ),
          if (versionLabel != null) ...[
            const SizedBox(height: AppLayout.space12),
            Text(
              versionLabel!,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppLayout.space12),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsValueRow extends StatelessWidget {
  const _SettingsValueRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value),
          const SizedBox(width: AppLayout.space8),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  const _SettingsActionRow({
    super.key,
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}
