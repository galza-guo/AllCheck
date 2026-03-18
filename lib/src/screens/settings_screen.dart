import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../about/app_metadata.dart';
import '../about/privacy_policy_screen.dart';
import '../about/support_screen.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../models/app_settings.dart';
import '../state/app_state.dart';

enum SettingsScreenResult { replayOnboarding }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.appMetadataProvider = const PackageInfoAppMetadataProvider(),
  });

  final AppMetadataProvider appMetadataProvider;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final Future<AppMetadata> _metadataFuture =
      widget.appMetadataProvider.load();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _SettingsCard(
              title: l10n.settingsPreferences,
              children: [
                _SettingsValueRow(
                  key: const ValueKey<String>('settings-language-row'),
                  title: l10n.settingsLanguage,
                  subtitle: l10n.settingsLanguageDescription,
                  value: _languageLabel(l10n, state.localeMode),
                  onTap: () => _showLanguageSheet(context, state),
                ),
                const SizedBox(height: 10),
                _SettingsValueRow(
                  key: const ValueKey<String>('settings-reset-row'),
                  title: l10n.settingsResetBehavior,
                  subtitle: l10n.settingsResetBehaviorDescription,
                  value: _resetModeLabel(l10n, state.hiddenResetMode),
                  onTap: () => _showResetModeSheet(context, state),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SettingsCard(
              title: l10n.settingsOnboarding,
              children: [
                _SettingsActionRow(
                  key: const ValueKey<String>('settings-replay-row'),
                  title: l10n.settingsReplayOnboarding,
                  subtitle: l10n.settingsReplayOnboardingDescription,
                  onTap: () => _confirmReplayOnboarding(context),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SettingsCard(
              title: l10n.settingsAbout,
              children: [
                Text(
                  l10n.settingsAboutDescription,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                _SettingsActionRow(
                  key: const ValueKey<String>('settings-privacy-row'),
                  title: l10n.settingsPrivacyPolicy,
                  subtitle: l10n.settingsPrivacyPolicyDescription,
                  onTap: () => _openPrivacyPolicy(context),
                ),
                const SizedBox(height: 10),
                _SettingsActionRow(
                  key: const ValueKey<String>('settings-support-row'),
                  title: l10n.settingsSupport,
                  subtitle: l10n.settingsSupportDescription,
                  onTap: () => _openSupport(context),
                ),
                const SizedBox(height: 14),
                FutureBuilder<AppMetadata>(
                  future: _metadataFuture,
                  builder: (context, snapshot) {
                    final versionLabel = snapshot.data?.versionLabel;
                    if (versionLabel == null) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.settingsVersion,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            versionLabel,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Text(
                  l10n.settingsStoredLocally,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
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
            ],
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
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PrivacyPolicyScreen(),
      ),
    );
  }

  Future<void> _openSupport(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SupportScreen(),
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, AppLocaleMode mode) {
    return switch (mode) {
      AppLocaleMode.system => l10n.settingsLanguageSystem,
      AppLocaleMode.english => l10n.settingsLanguageEnglish,
      AppLocaleMode.chinese => l10n.settingsLanguageChinese,
    };
  }

  String _resetModeLabel(AppLocalizations l10n, HiddenResetMode mode) {
    return switch (mode) {
      HiddenResetMode.auto => l10n.settingsResetBehaviorAutomatic,
      HiddenResetMode.shake => l10n.settingsResetBehaviorShake,
      HiddenResetMode.longPress => l10n.settingsResetBehaviorLongPress,
    };
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(
            alpha: 0.45,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingsValueRow extends StatelessWidget {
  const _SettingsValueRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value),
          const SizedBox(width: 6),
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
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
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
