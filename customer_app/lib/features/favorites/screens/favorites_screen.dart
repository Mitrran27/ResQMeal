// lib/features/favorites/screens/favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';

final favoritesProvider = FutureProvider<List<Store>>((ref) async {
  final api = ref.read(apiClientProvider);
  final res = await api.get('/favorites');
  return (res.data as List).map((j) => Store.fromJson(j)).toList();
});

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Stores')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (stores) {
          if (stores.isEmpty) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('❤️', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('No saved stores yet', style: AppText.h4),
            SizedBox(height: 4),
            Text('Tap ❤️ on any store to save it here', style: TextStyle(color: AppColors.gray600)),
          ]));
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(favoritesProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: stores.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final s = stores[i];
                return GestureDetector(
                  onTap: () => context.push('/store/${s.id}'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: s.logoUrl != null
                          ? CachedNetworkImage(imageUrl: s.logoUrl!, width: 56, height: 56, fit: BoxFit.cover)
                          : Container(width: 56, height: 56, color: AppColors.green100, child: Center(child: Text(s.storeName[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.green500)))),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.storeName, style: AppText.label),
                        const SizedBox(height: 2),
                        Text(s.address, style: const TextStyle(color: AppColors.gray600, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.star_rounded, color: AppColors.yellow400, size: 14),
                          const SizedBox(width: 2),
                          Text('${s.ratingAvg.toStringAsFixed(1)} (${s.ratingCount})', style: const TextStyle(fontSize: 12, color: AppColors.gray600, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          ...s.tags.take(2).map((t) => Container(margin: const EdgeInsets.only(right: 4), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.green50, borderRadius: BorderRadius.circular(100)), child: Text(t, style: const TextStyle(fontSize: 10, color: AppColors.green500, fontWeight: FontWeight.w700)))),
                        ]),
                      ])),
                      IconButton(
                        icon: const Icon(Icons.favorite, color: AppColors.error),
                        onPressed: () async {
                          await ref.read(apiClientProvider).post('/favorites/${s.id}');
                          ref.invalidate(favoritesProvider);
                        },
                      ),
                    ]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
