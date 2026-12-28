import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/task_models.dart';
import '../../providers/app_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('NOTIFIKASI'),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => provider.loadNotifications(),
        child: provider.isLoadingNotifications && provider.notifications.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : provider.notificationsError != null &&
                    provider.notifications.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.notifications_off_outlined,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            provider.notificationsError!,
                            textAlign: TextAlign.center,
                            style:
                                const TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => provider.loadNotifications(),
                            child: const Text('Muat Ulang'),
                          ),
                        ],
                      ),
                    ),
                  )
                : provider.notifications.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 140),
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 54,
                            color: AppColors.textMuted,
                          ),
                          SizedBox(height: 12),
                          Center(
                            child: Text(
                              'Belum ada notifikasi saat ini',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.notifications.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) => _NotificationTile(
                          item: provider.notifications[idx],
                        ),
                      ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationItemModel item;

  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isHigh = item.priority == 'high';
    final iconBg = isHigh ? AppColors.terlambatBg : AppColors.hariKerjaBg;
    final iconFg = isHigh ? AppColors.terlambatFg : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.type.toUpperCase() == 'ATTENDANCE'
                  ? Icons.access_time_filled_rounded
                  : Icons.notifications_active_rounded,
              color: iconFg,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (isHigh)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.priorityHighBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Penting',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.priorityHighFg,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (item.createdAt.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    DateHelper.formatShortDate(item.createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
