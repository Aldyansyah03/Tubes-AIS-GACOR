import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _sendMessage(String content) {
    if (content.trim().isEmpty) return;
    context.read<AppProvider>().sendMessage(content.trim());
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 200,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendSuggestion(String text) => _sendMessage(text);

  void _handleAction(QuickAction action) {
    switch (action.action) {
      case 'open_diagnostic':
        context.push('/signal-diagnostic');
      case 'open_map':
        context.push('/issue-map');
      case 'open_tickets':
        context.push('/ticket-tracking');
      default:
        _sendMessage(action.label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<AppProvider>().chatMessages;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Asisten SinyalCare', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('Online', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (ctx, i) {
                final msg = messages[i];
                return _ChatBubble(
                  message: msg,
                  onSuggestionTap: _sendSuggestion,
                  onActionTap: _handleAction,
                );
              },
            ),
          ),
          // Quick action chips
          Container(
            height: 44,
            color: AppColors.surface,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _QuickChip(label: 'Cek sinyal saya', onTap: () => _sendMessage('Cek sinyal saya')),
                const SizedBox(width: 8),
                _QuickChip(label: 'Cek kuota', onTap: () => _sendMessage('Cek kuota saya')),
                const SizedBox(width: 8),
                _QuickChip(label: 'Status tiket', onTap: () => _sendMessage('Status tiket saya')),
                const SizedBox(width: 8),
                _QuickChip(label: 'Ada promo apa?', onTap: () => _sendMessage('Ada promo apa?')),
                const SizedBox(width: 8),
                _QuickChip(label: 'Diagnosa', onTap: () => _sendMessage('Mulai diagnosa')),
              ],
            ),
          ),
          // Input
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: const Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.primary, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        filled: true,
                        fillColor: AppColors.gray50,
                      ),
                      onSubmitted: _sendMessage,
                      textInputAction: TextInputAction.send,
                      maxLines: 3,
                      minLines: 1,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _sendMessage(_ctrl.text),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final void Function(String) onSuggestionTap;
  final void Function(QuickAction) onActionTap;

  const _ChatBubble({
    required this.message,
    required this.onSuggestionTap,
    required this.onActionTap,
  });

  bool get _isUser => message.role == 'user';

  IconData _actionIcon(String icon) {
    switch (icon) {
      case 'speed':
        return Icons.speed_rounded;
      case 'map':
        return Icons.map_rounded;
      case 'ticket':
        return Icons.confirmation_number_rounded;
      case 'gift':
        return Icons.card_giftcard_rounded;
      case 'help':
        return Icons.help_outline_rounded;
      default:
        return Icons.arrow_forward_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: _isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!_isUser)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.support_agent, color: Colors.white, size: 12),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Asisten · ${formatTimeAgo(message.timestamp)}',
                    style: TextStyle(fontSize: 11, color: AppColors.gray400),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _isUser ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(16).copyWith(
                      bottomRight: _isUser ? const Radius.circular(4) : null,
                      bottomLeft: !_isUser ? const Radius.circular(4) : null,
                    ),
                    border: _isUser ? null : Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    message.content,
                    style: TextStyle(
                      color: _isUser ? Colors.white : AppColors.gray800,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isUser)
            Padding(
              padding: const EdgeInsets.only(right: 4, top: 4),
              child: Text(
                formatTimeAgo(message.timestamp),
                style: TextStyle(fontSize: 11, color: AppColors.gray400),
              ),
            ),
          // Suggestions
          if (!_isUser && message.suggestions != null && message.suggestions!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: message.suggestions!.map((sug) {
                return GestureDetector(
                  onTap: () => onSuggestionTap(sug),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      sug,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          // Quick action buttons (deep links)
          if (!_isUser && message.actions != null && message.actions!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: message.actions!.map((act) {
                return GestureDetector(
                  onTap: () => onActionTap(act),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_actionIcon(act.icon), size: 13, color: Colors.white),
                        const SizedBox(width: 5),
                        Text(
                          act.label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.gray600, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
