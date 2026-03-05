// lib/features/news/presentation/pages/notification_settings_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_provider.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: isDark ? const Color(0xFF0F0F1A) : Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Master Toggle Card ───────────────────────────────────────────
          _SettingsCard(
            isDark: isDark,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          settings.enabled
                              ? const Color(0xFF1A237E).withOpacity(0.12)
                              : (isDark
                                  ? const Color(0xFF2D2D3D)
                                  : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      settings.enabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_rounded,
                      color:
                          settings.enabled
                              ? const Color(0xFF1A237E)
                              : (isDark
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFF9CA3AF)),
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Background News Alerts',
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    settings.enabled
                        ? 'Checking for news every ${_intervalLabel(settings.intervalHours)}'
                        : 'Get notified when new articles arrive',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: Switch(
                    value: settings.enabled,
                    onChanged: (_) async {
                      final success = await notifier.toggleNotifications();
                      if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Permission denied. Enable notifications in device settings.',
                            ),
                          ),
                        );
                      }
                    },
                    activeColor: const Color(0xFF1A237E),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Interval Picker ──────────────────────────────────────────────
          AnimatedOpacity(
            opacity: settings.enabled ? 1.0 : 0.4,
            duration: const Duration(milliseconds: 200),
            child: _SettingsCard(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 4, bottom: 12),
                    child: Text(
                      'Check Frequency',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  ..._intervalOptions.map((option) {
                    final isSelected =
                        settings.intervalHours == option['hours'];
                    return _IntervalTile(
                      label: option['label'] as String,
                      sublabel: option['sublabel'] as String,
                      hours: option['hours'] as int,
                      isSelected: isSelected,
                      isDark: isDark,
                      enabled: settings.enabled,
                      onTap: () => notifier.setInterval(option['hours'] as int),
                    );
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Info Card ────────────────────────────────────────────────────
        ],
      ),
    );
  }

  String _intervalLabel(int hours) {
    if (hours < 1) return '${(hours * 60).round()} minutes';
    if (hours == 1) return 'hour';
    return '$hours hours';
  }

  static const List<Map<String, dynamic>> _intervalOptions = [
    {
      'label': 'Every 15 minutes',
      'sublabel': 'Most frequent (battery intensive)',
      'hours': 0,
    },
    {'label': 'Every hour', 'sublabel': 'Recommended', 'hours': 1},
    {'label': 'Every 2 hours', 'sublabel': 'Balanced', 'hours': 2},
    {'label': 'Every 6 hours', 'sublabel': 'Battery friendly', 'hours': 6},
    {'label': 'Every 12 hours', 'sublabel': 'Twice a day', 'hours': 12},
  ];
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const _SettingsCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:
                isDark
                    ? Colors.black.withOpacity(0.2)
                    : Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _IntervalTile extends StatelessWidget {
  final String label;
  final String sublabel;
  final int hours;
  final bool isSelected;
  final bool isDark;
  final bool enabled;
  final VoidCallback onTap;

  const _IntervalTile({
    required this.label,
    required this.sublabel,
    required this.hours,
    required this.isSelected,
    required this.isDark,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? const Color(0xFF1A237E).withOpacity(isDark ? 0.25 : 0.08)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected
                    ? const Color(0xFF1A237E).withOpacity(0.5)
                    : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color:
                          isSelected
                              ? (isDark
                                  ? const Color(0xFF9FA8DA)
                                  : const Color(0xFF1A237E))
                              : null,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  Text(sublabel, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color:
                    isDark ? const Color(0xFF7986CB) : const Color(0xFF1A237E),
                size: 20,
              )
            else
              Icon(
                Icons.radio_button_unchecked_rounded,
                color:
                    isDark ? const Color(0xFF4B5563) : const Color(0xFFD1D5DB),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
