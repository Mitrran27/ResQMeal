// lib/features/notifications/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';

final notificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  final api = ref.read(apiClientProvider);
  final res = await api.get('/notifications');
  return (res.data['items'] as List).map((j) => AppNotification.fromJson(j)).toList();
});

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [TextButton(onPressed: () async {
          await ref.read(apiClientProvider).patch('/notifications/read-all');
          ref.invalidate(notificationsProvider);
        }, child: const Text('Mark all read', style: TextStyle(color: AppColors.green500)))],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (notifs) {
          if (notifs.isEmpty) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('🔔', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('No notifications yet', style: AppText.h4),
          ]));
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView.separated(
              itemCount: notifs.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final n = notifs[i];
                return ListTile(
                  tileColor: n.isRead ? null : AppColors.green50,
                  leading: CircleAvatar(
                    backgroundColor: _typeColor(n.type).withOpacity(0.15),
                    child: Text(_typeIcon(n.type), style: const TextStyle(fontSize: 20)),
                  ),
                  title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n.message, style: const TextStyle(fontSize: 13, color: AppColors.gray600)),
                    const SizedBox(height: 2),
                    Text(timeago.format(n.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.gray400)),
                  ]),
                  isThreeLine: true,
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _typeIcon(String type) {
    switch (type) {
      case 'new_listing': return '🍱';
      case 'reservation_confirmed': return '✅';
      case 'order_collected': return '🎉';
      case 'new_message': return '💬';
      default: return '🔔';
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'new_listing': return AppColors.green500;
      case 'reservation_confirmed': return AppColors.green500;
      case 'order_collected': return const Color(0xFF2563EB);
      case 'new_message': return AppColors.orange400;
      default: return AppColors.gray600;
    }
  }
}
