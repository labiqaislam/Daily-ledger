import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../../core/notifications/background_fetch_worker.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../injection_container.dart';

class NotificationSettings {
  final bool enabled;
  final int intervalHours;

  const NotificationSettings({this.enabled = false, this.intervalHours = 1});

  NotificationSettings copyWith({bool? enabled, int? intervalHours}) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      intervalHours: intervalHours ?? this.intervalHours,
    );
  }
}

class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  final Box _settingsBox;

  static const String _enabledKey = 'notifications_enabled';
  static const String _intervalKey = 'notifications_interval_hours';

  NotificationSettingsNotifier(this._settingsBox)
    : super(const NotificationSettings()) {
    _loadFromHive();
  }

  void _loadFromHive() {
    final enabled = _settingsBox.get(_enabledKey, defaultValue: false) as bool;
    final interval = _settingsBox.get(_intervalKey, defaultValue: 1) as int;
    state = NotificationSettings(enabled: enabled, intervalHours: interval);
  }

  Future<bool> toggleNotifications() async {
    if (!state.enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return false;

      await BackgroundFetchWorker.registerPeriodicFetch(
        hours: state.intervalHours,
      );
      state = state.copyWith(enabled: true);
      await _settingsBox.put(_enabledKey, true);
      return true;
    } else {
      // Turning OFF
      await BackgroundFetchWorker.cancelAll();
      await NotificationService.instance.cancelAll();
      state = state.copyWith(enabled: false);
      await _settingsBox.put(_enabledKey, false);
      return true;
    }
  }

  Future<void> setInterval(int hours) async {
    state = state.copyWith(intervalHours: hours);
    await _settingsBox.put(_intervalKey, hours);

    if (state.enabled) {
      await BackgroundFetchWorker.registerPeriodicFetch(hours: hours);
    }
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>((
      ref,
    ) {
      return NotificationSettingsNotifier(sl<Box>(instanceName: 'settings'));
    });
