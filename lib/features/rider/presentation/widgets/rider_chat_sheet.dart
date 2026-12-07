import 'package:flutter/material.dart';

import 'package:restaurant_partner/app/theme/app_colors.dart';
import 'package:restaurant_partner/features/rider/data/rider_repository.dart';

void showRiderChatSheet(
    BuildContext context, RiderRepository repo, String orderId) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RiderChatSheet(repo: repo, orderId: orderId),
  );
}

class _RiderChatSheet extends StatefulWidget {
  const _RiderChatSheet({required this.repo, required this.orderId});
  final RiderRepository repo;
  final String orderId;

  @override
  State<_RiderChatSheet> createState() => _RiderChatSheetState();
}

class _RiderChatSheetState extends State<_RiderChatSheet> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    final ok = await widget.repo.sendMessage(widget.orderId, text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _ctrl.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Message sent')));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Chat unavailable')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Chat with Rider',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: OxroColors.text)),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            decoration: InputDecoration(
              hintText: 'Type a message...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sending ? null : _send,
              style: ElevatedButton.styleFrom(
                  backgroundColor: OxroColors.orange,
                  foregroundColor: Colors.white),
              child: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Send'),
            ),
          ),
        ],
      ),
    );
  }
}
