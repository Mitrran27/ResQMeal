// lib/features/chat/screens/chat_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_theme.dart';

final chatListProvider = FutureProvider<List<dynamic>>((ref) async {
  final res = await ref.read(apiClientProvider).get('/chats');
  return res.data as List;
});

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(chatListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (chats) {
          if (chats.isEmpty) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('💬', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('No messages yet', style: AppText.h4),
            SizedBox(height: 4),
            Text('Chat with vendors about your orders', style: TextStyle(color: AppColors.gray600)),
          ]));
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = chats[i];
              final unread = (c['my_unread'] as int? ?? 0);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.green100,
                  backgroundImage: c['store_logo'] != null ? NetworkImage(c['store_logo']) : null,
                  child: c['store_logo'] == null ? Text((c['store_name'] ?? '?')[0], style: const TextStyle(color: AppColors.green500, fontWeight: FontWeight.w800)) : null,
                ),
                title: Row(children: [
                  Expanded(child: Text(c['store_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                  if (c['last_message_at'] != null) Text(timeago.format(DateTime.parse(c['last_message_at'])), style: const TextStyle(fontSize: 11, color: AppColors.gray400)),
                ]),
                subtitle: Row(children: [
                  Expanded(child: Text(c['last_message'] ?? 'Start a conversation', style: TextStyle(fontSize: 13, color: unread > 0 ? AppColors.gray900 : AppColors.gray600, fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w400), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  if (unread > 0) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.green500, borderRadius: BorderRadius.circular(100)),
                    child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ]),
                onTap: () => context.push('/chat/${c['id']}'),
              );
            },
          );
        },
      ),
    );
  }
}

// lib/features/chat/screens/chat_detail_screen.dart
class ChatDetailScreen extends ConsumerStatefulWidget {
  final String chatId;
  const ChatDetailScreen({super.key, required this.chatId});
  @override ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  List<dynamic> _messages = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final res = await ref.read(apiClientProvider).get('/chats/${widget.chatId}/messages');
      setState(() { _messages = res.data as List; _loading = false; });
      WidgetsBinding.instance.addPostFrameCallback((_) { if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent); });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    try {
      final res = await ref.read(apiClientProvider).post('/chats/${widget.chatId}/send', data: {'message': text});
      setState(() => _messages.add(res.data));
      WidgetsBinding.instance.addPostFrameCallback((_) { if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut); });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : Column(children: [
        Expanded(child: ListView.builder(
          controller: _scroll, padding: const EdgeInsets.all(16),
          itemCount: _messages.length,
          itemBuilder: (_, i) {
            final m = _messages[i];
            final isMe = m['sender_id'] == ref.read(authUserIdProvider);
            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                decoration: BoxDecoration(
                  color: isMe ? AppColors.green500 : AppColors.gray100,
                  borderRadius: BorderRadius.circular(18).copyWith(bottomRight: isMe ? const Radius.circular(4) : null, bottomLeft: !isMe ? const Radius.circular(4) : null),
                ),
                child: Text(m['message'] ?? '', style: TextStyle(color: isMe ? Colors.white : AppColors.gray900, fontSize: 14)),
              ),
            );
          },
        )),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          decoration: const BoxDecoration(color: AppColors.white, border: Border(top: BorderSide(color: AppColors.gray200))),
          child: SafeArea(child: Row(children: [
            Expanded(child: TextField(
              controller: _ctrl,
              maxLines: null, textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Type a message...', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
            )),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _send,
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: AppColors.green500, borderRadius: BorderRadius.circular(100)),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ])),
        ),
      ]),
    );
  }
}

final authUserIdProvider = Provider<String>((ref) => '');
