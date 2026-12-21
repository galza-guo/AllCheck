import 'package:flutter/material.dart';

String checkTime(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final l10n = MaterialLocalizations.of(context);
  final clock = l10n.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  final now = DateTime.now();
  if (DateUtils.isSameDay(now, local)) return clock;
  if (local.year != now.year) return '${l10n.formatShortDate(local)} · $clock';
  return '${l10n.formatMediumDate(local)} · $clock';
}
