import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AllCheckAppBar(title: Text(l10n.settingsPrivacyPolicy)),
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
              _PolicyCard(
                lines: [
                  l10n.privacyPolicyStoredLocally,
                  l10n.privacyPolicyNoAccounts,
                  l10n.privacyPolicyNoTracking,
                  l10n.privacyPolicyMotion,
                  l10n.privacyPolicyNotifications,
                  l10n.privacyPolicySharing,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(Icons.circle, size: AppLayout.space8),
                ),
                const SizedBox(width: AppLayout.space12),
                Expanded(child: Text(line)),
              ],
            ),
            if (line != lines.last) const SizedBox(height: AppLayout.space16),
          ],
        ],
      ),
    );
  }
}
