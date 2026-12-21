import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'state/app_state.dart';

/// Publish only the names and IDs needed by the Home Screen menu.
class ChecklistShortcuts {
  ChecklistShortcuts(this.state, this.open);

  final AppState state;
  final ValueChanged<String> open;
  static const _channel = MethodChannel('allcheck/shortcuts');
  Map<String, String>? _lastMenu;

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openChecklist') open(call.arguments as String);
    });
    state.addListener(_refresh);
    await _publish();
  }

  void _refresh() => unawaited(_publish());

  Future<void> _publish() async {
    final menu = {
      for (final c in state.deviceLibrary.take(4))
        c.id: c.run.started && !c.isReady ? c.runTitle : c.title,
    };
    if (mapEquals(menu, _lastMenu) &&
        listEquals(menu.keys.toList(), _lastMenu?.keys.toList())) {
      return;
    }
    try {
      final pending = await _channel.invokeMethod<String>('update', [
        for (final entry in menu.entries)
          {'id': entry.key, 'title': entry.value},
      ]);
      _lastMenu = menu;
      if (pending != null) open(pending);
    } on MissingPluginException {
      // The library is still available if the native menu is unsupported.
    } on PlatformException {
      // A later update can retry.
    }
  }
}
