import 'package:finmanage/core/theme/fino_design_tokens.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _NotificationType { limit, subscription, app }

class _NotificationItem {
  const _NotificationItem(
    this.type,
    this.title,
    this.body,
    this.time,
    this.read,
  );
  final _NotificationType type;
  final String title;
  final String body;
  final String time;
  final bool read;
  _NotificationItem copyWith({bool? read}) =>
      _NotificationItem(type, title, body, time, read ?? this.read);
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationType? _filter;
  late List<_NotificationItem> _items;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final l10n = AppLocalizations.of(context);
    final home = ref.read(homePreviewProvider);
    if (!home.isDemo) {
      _items = [];
      _initialized = true;
      return;
    }
    final unreadCount = home.unreadNotificationCount;
    _items = [
      _NotificationItem(
        _NotificationType.subscription,
        l10n.notificationsSubscriptionTitle,
        l10n.notificationsSubscriptionBody,
        l10n.notificationsYesterday,
        unreadCount == 0,
      ),
      _NotificationItem(
        _NotificationType.app,
        l10n.notificationsAppTitle,
        l10n.notificationsAppBody,
        l10n.notificationsYesterday,
        true,
      ),
    ];
    _initialized = true;
  }

  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final l10n = AppLocalizations.of(context);
    final filters = <(_NotificationType?, String)>[
      (null, l10n.notificationsFilterAll),
      (_NotificationType.limit, l10n.notificationsFilterLimit),
      (_NotificationType.subscription, l10n.notificationsFilterSubscription),
      (_NotificationType.app, l10n.notificationsFilterApp),
    ];
    final visible = _items
        .where((item) => _filter == null || item.type == _filter)
        .toList();
    final hasUnread = _items.any((item) => !item.read);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
        title: Text(l10n.homeNotifications),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: () => setState(() {
                _items = _items
                    .map((item) => item.copyWith(read: true))
                    .toList();
                ref
                    .read(homePreviewProvider.notifier)
                    .setUnreadNotificationCount(0);
              }),
              child: Text(l10n.notificationsMarkAllRead),
            ),
        ],
        backgroundColor: colors.bg,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final entry in filters) ...[
                  ChoiceChip(
                    label: Text(entry.$2),
                    selected: _filter == entry.$1,
                    onSelected: (_) => setState(() => _filter = entry.$1),
                    selectedColor: colors.safeBg,
                    checkmarkColor: colors.safe,
                    labelStyle: context.finoText.labelMedium?.copyWith(
                      color: _filter == entry.$1
                          ? colors.safe
                          : colors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide(
                      color: _filter == entry.$1
                          ? colors.safe
                          : colors.cardBorder,
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: FinoRadius.all(18),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Text(
                l10n.notificationsEmpty,
                style: context.finoText.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            for (var i = 0; i < visible.length; i++) ...[
              _NotificationTile(
                item: visible[i],
                onTap: () => _markRead(visible[i]),
              ),
              if (i != visible.length - 1) const SizedBox(height: 9),
            ],
        ],
      ),
    );
  }

  void _markRead(_NotificationItem item) => setState(() {
    final index = _items.indexOf(item);
    if (index >= 0) _items[index] = item.copyWith(read: true);
    ref
        .read(homePreviewProvider.notifier)
        .setUnreadNotificationCount(
          _items.where((notification) => !notification.read).length,
        );
  });
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});
  final _NotificationItem item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final (icon, color, background) = switch (item.type) {
      _NotificationType.limit => (
        LucideIcons.triangleAlert,
        colors.warn,
        colors.warnBg,
      ),
      _NotificationType.subscription => (
        LucideIcons.repeat,
        colors.safe,
        colors.safeBg,
      ),
      _NotificationType.app => (LucideIcons.sparkles, colors.ai, colors.aiBg),
    };
    final typeLabel = switch (item.type) {
      _NotificationType.limit => AppLocalizations.of(
        context,
      ).notificationsFilterLimit,
      _NotificationType.subscription => AppLocalizations.of(
        context,
      ).notificationsFilterSubscription,
      _NotificationType.app => AppLocalizations.of(
        context,
      ).notificationsFilterApp,
    };
    return Material(
      color: colors.cardBg,
      borderRadius: FinoRadius.all(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: FinoRadius.all(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: FinoRadius.all(16),
            border: Border.all(
              color: item.read
                  ? colors.cardBorder
                  : colors.safe.withValues(alpha: .55),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: FinoRadius.all(12),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            typeLabel,
                            style: context.finoText.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          item.time,
                          style: context.finoText.labelSmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        if (!item.read) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: colors.safe,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      style: context.finoText.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.body,
                      style: context.finoText.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
