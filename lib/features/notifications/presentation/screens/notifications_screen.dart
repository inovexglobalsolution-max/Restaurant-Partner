import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/notifications_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _repo = const NotificationsRepository();
  bool _loading = true;
  String? _error;
  List<PartnerNotification> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _repo.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _items = PartnerNotification.fallback;
        _loading = false;
        _error = 'Could not load notifications.';
      });
    }
  }

  Future<void> _markRead(PartnerNotification n) async {
    if (n.isRead) return;
    setState(() {
      _items = _items
          .map((e) => e.id == n.id ? e.copyWith(readAt: DateTime.now()) : e)
          .toList();
    });
    await _repo.markRead(n.id);
  }

  Future<void> _markAllRead() async {
    final now = DateTime.now();
    setState(() {
      _items = _items.map((e) => e.isRead ? e : e.copyWith(readAt: now)).toList();
    });
    await _repo.markAllRead();
  }

  String _timeLabel(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${local.day}/${local.month} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((e) => !e.isRead).length;
    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 120),
                        Icon(Icons.notifications_none_rounded, size: 64, color: OxroColors.muted),
                        SizedBox(height: 12),
                        Center(child: Text('No notifications yet', style: TextStyle(color: OxroColors.muted, fontSize: 16, fontWeight: FontWeight.w600))),
                        SizedBox(height: 6),
                        Center(child: Text('Order alerts and partner updates will appear here.', style: TextStyle(color: OxroColors.muted))),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _items.length + (_error != null ? 1 : 0),
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        if (_error != null && index == 0) {
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: const Color(0xFFFFF1F2), borderRadius: BorderRadius.circular(12)),
                            child: Text(_error!, style: const TextStyle(color: Color(0xFFBE123C))),
                          );
                        }
                        final n = _items[_error != null ? index - 1 : index];
                        final unreadItem = !n.isRead;
                        return Material(
                          color: unreadItem ? const Color(0xFFF4F7FF) : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: unreadItem ? const Color(0xFFBFDBFE) : const Color(0xFFE5E7EB)),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _markRead(n),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: unreadItem ? OxroColors.orange.withValues(alpha: 0.12) : const Color(0xFFF3F4F6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.notifications_rounded, color: unreadItem ? OxroColors.orange : OxroColors.muted, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(n.title, style: TextStyle(fontWeight: unreadItem ? FontWeight.w700 : FontWeight.w600, color: OxroColors.text, fontSize: 14))),
                                            if (n.createdAt != null)
                                              Text(_timeLabel(n.createdAt), style: const TextStyle(fontSize: 11, color: OxroColors.muted)),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(n.body, style: const TextStyle(fontSize: 12, color: OxroColors.muted, height: 1.35)),
                                      ],
                                    ),
                                  ),
                                  if (unreadItem)
                                    Container(width: 8, height: 8, margin: const EdgeInsets.only(left: 8, top: 6), decoration: const BoxDecoration(color: OxroColors.orange, shape: BoxShape.circle)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
