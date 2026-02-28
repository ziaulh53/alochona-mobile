import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/message.dart';
import '../../../providers/messenger_provider.dart';
import 'reply_preview.dart';

class MessageInput extends StatefulWidget {
  final String conversationId;

  const MessageInput({super.key, required this.conversationId});

  @override
  State<MessageInput> createState() => MessageInputState();
}

class MessageInputState extends State<MessageInput> {
  final _controller = TextEditingController();
  Message? _replyTo;
  Timer? _typingTimer;
  bool _isTyping = false;

  void setReplyTo(Message message) {
    setState(() => _replyTo = message);
  }

  @override
  void dispose() {
    _controller.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final messenger = context.read<MessengerProvider>();

    if (text.isNotEmpty && !_isTyping) {
      _isTyping = true;
      messenger.startTyping(widget.conversationId);
    }

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      if (_isTyping) {
        _isTyping = false;
        messenger.stopTyping(widget.conversationId);
      }
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final messenger = context.read<MessengerProvider>();
    messenger.sendMessage(
      widget.conversationId,
      text,
      replyToId: _replyTo?.id,
    );

    _controller.clear();
    setState(() => _replyTo = null);

    if (_isTyping) {
      _isTyping = false;
      messenger.stopTyping(widget.conversationId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_replyTo != null)
          ReplyPreview(
            message: _replyTo!,
            onCancel: () => setState(() => _replyTo = null),
          ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: _onTextChanged,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    maxLines: 4,
                    minLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
