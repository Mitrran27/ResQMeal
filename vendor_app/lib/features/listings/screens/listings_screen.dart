// lib/features/listings/screens/listings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/vendor_auth_provider.dart';

final vendorListingsProvider = FutureProvider<List<Map<String,dynamic>>>((ref) async {
  final store = await ref.watch(myStoreProvider.future);
  if (store == null) return [];
  final res = await ref.read(apiClientProvider).get('/stores/${store['id']}/listings');
  return (res.data as List).cast<Map<String,dynamic>>();
});

class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vendorListingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Listings'),
        actions: [IconButton(icon: const Icon(Icons.add_rounded, color: AppColors.orange400, size: 28), onPressed: () => _showCreateSheet(context, ref))],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (listings) {
          if (listings.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('🏷️', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('No listings yet', style: AppText.h4),
            const SizedBox(height: 8),
            const Text('Post your first deal and start reducing waste!', style: TextStyle(color: AppColors.gray600)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => _showCreateSheet(context, ref), style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange400), child: const Text('Post a Deal')),
          ]));
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(vendorListingsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: listings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _ListingCard(listing: listings[i], onRefresh: () => ref.invalidate(vendorListingsProvider)),
            ),
          );
        },
      ),
    );
  }

  void _showCreateSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _CreateListingSheet(onCreated: () => ref.invalidate(vendorListingsProvider)),
    );
  }
}

class _ListingCard extends ConsumerWidget {
  final Map<String,dynamic> listing;
  final VoidCallback onRefresh;
  const _ListingCard({required this.listing, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = listing['status'] as String;
    final statusColor = {'active': AppColors.green500, 'sold_out': AppColors.orange400, 'expired': AppColors.gray400, 'cancelled': AppColors.error}[status] ?? AppColors.gray400;

    return Container(
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
      child: Column(children: [
        Padding(padding: const EdgeInsets.all(14), child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: listing['image_url'] != null
              ? Image.network(listing['image_url'], width: 64, height: 64, fit: BoxFit.cover)
              : Container(width: 64, height: 64, color: AppColors.green50, child: const Center(child: Text('🍱', style: TextStyle(fontSize: 28)))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(listing['title'] ?? '', style: AppText.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(100)),
                child: Text(status.replaceAll('_', ' '), style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.w800)),
              ),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              Text('RM${(listing['discounted_price'] as num).toStringAsFixed(2)}', style: const TextStyle(color: AppColors.orange400, fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(width: 6),
              Text('RM${(listing['original_price'] as num).toStringAsFixed(2)}', style: const TextStyle(color: AppColors.gray400, fontSize: 12, decoration: TextDecoration.lineThrough)),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              Text('📦 ${listing['quantity_available']}/${listing['quantity_total']} left', style: const TextStyle(fontSize: 12, color: AppColors.gray600)),
              const SizedBox(width: 10),
              Text('⏰ ${_fmtTime(listing['pickup_end'])}', style: const TextStyle(fontSize: 12, color: AppColors.gray600)),
            ]),
          ])),
        ])),
        if (status == 'active') Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () => _showEditSheet(context, ref),
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: const Text('Edit', style: TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), side: const BorderSide(color: AppColors.green500), foregroundColor: AppColors.green500),
            )),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(
              onPressed: () => _cancelListing(context, ref),
              icon: const Icon(Icons.cancel_outlined, size: 15),
              label: const Text('Cancel', style: TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), side: const BorderSide(color: AppColors.error), foregroundColor: AppColors.error),
            )),
          ]),
        ),
      ]),
    );
  }

  String _fmtTime(dynamic v) {
    if (v == null) return '';
    final dt = DateTime.parse(v.toString()).toLocal();
    return '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  }

  void _showEditSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _CreateListingSheet(existing: listing, onCreated: onRefresh));
  }

  void _cancelListing(BuildContext context, WidgetRef ref) {
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Cancel Listing?'),
      content: const Text('Existing reservations will be notified.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () async {
            Navigator.pop(context);
            await ref.read(apiClientProvider).delete('/listings/${listing['id']}');
            onRefresh();
          },
          child: const Text('Cancel Listing'),
        ),
      ],
    ));
  }
}

class _CreateListingSheet extends ConsumerStatefulWidget {
  final Map<String,dynamic>? existing;
  final VoidCallback onCreated;
  const _CreateListingSheet({this.existing, required this.onCreated});
  @override ConsumerState<_CreateListingSheet> createState() => _CreateListingSheetState();
}

class _CreateListingSheetState extends ConsumerState<_CreateListingSheet> {
  final _key = GlobalKey<FormState>();
  late final _titleCtrl   = TextEditingController(text: widget.existing?['title']);
  late final _descCtrl    = TextEditingController(text: widget.existing?['description']);
  late final _origCtrl    = TextEditingController(text: widget.existing?['original_price']?.toString());
  late final _discCtrl    = TextEditingController(text: widget.existing?['discounted_price']?.toString());
  late final _qtyCtrl     = TextEditingController(text: widget.existing?['quantity_total']?.toString());
  DateTime? _pickupStart, _pickupEnd;
  final List<String> _dietary = [];
  bool _saving = false;

  @override void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _origCtrl.dispose(); _discCtrl.dispose(); _qtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final store = await ref.read(myStoreProvider.future);
      if (store == null) return;
      final data = {
        'title': _titleCtrl.text.trim(), 'description': _descCtrl.text.trim(),
        'original_price': double.parse(_origCtrl.text), 'discounted_price': double.parse(_discCtrl.text),
        'quantity_total': int.parse(_qtyCtrl.text),
        'pickup_start': (_pickupStart ?? DateTime.now().add(const Duration(hours: 1))).toIso8601String(),
        'pickup_end': (_pickupEnd ?? DateTime.now().add(const Duration(hours: 4))).toIso8601String(),
        'dietary_tags': _dietary,
      };
      if (widget.existing != null) {
        await ref.read(apiClientProvider).patch('/listings/${widget.existing!['id']}', data: data);
      } else {
        await ref.read(apiClientProvider).post('/stores/${store['id']}/listings', data: data);
      }
      if (mounted) { Navigator.pop(context); widget.onCreated(); }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Form(key: _key, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.existing != null ? 'Edit Listing' : 'Post a New Deal', style: AppText.h3),
        const SizedBox(height: 20),
        TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Item Title *'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextFormField(controller: _origCtrl, decoration: const InputDecoration(labelText: 'Original Price (RM) *'), keyboardType: TextInputType.number, validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
          const SizedBox(width: 12),
          Expanded(child: TextFormField(controller: _discCtrl, decoration: const InputDecoration(labelText: 'Discounted Price (RM) *'), keyboardType: TextInputType.number, validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
        ]),
        const SizedBox(height: 12),
        TextFormField(controller: _qtyCtrl, decoration: const InputDecoration(labelText: 'Quantity *', prefixIcon: Icon(Icons.inventory_2_outlined)), keyboardType: TextInputType.number, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        Text('Dietary Tags', style: AppText.label.copyWith(color: AppColors.gray600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['vegan','vegetarian','halal','gluten-free'].map((t) => FilterChip(
          label: Text(t), selected: _dietary.contains(t),
          onSelected: (v) => setState(() => v ? _dietary.add(t) : _dietary.remove(t)),
          selectedColor: AppColors.green100, checkmarkColor: AppColors.green500,
        )).toList()),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange400),
          onPressed: _saving ? null : _save,
          child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(widget.existing != null ? 'Update Listing' : 'Post Deal ♻️'),
        )),
        const SizedBox(height: 8),
      ]))),
    );
  }
}
