import 'dart:math' show Random;
import 'package:flutter/material.dart';
import '../models/message.dart';
import '../models/chat_engine.dart';
import '../widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final _engine = ChatEngine();
  final _messages = <Message>[];
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _rand = Random();

  bool _isTyping = false;
  bool _inputEnabled = true;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _messages.add(Message(
            text: 'اهلاً! 😊 أنا رفيق، صاحبك الافتراضي الوفي. قولي، إيه اللي في بالك النهارده؟',
            sender: Sender.bot,
          ));
        });
        _scrollToBottom();
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty || !_inputEnabled) return;

    setState(() {
      _messages.add(Message(text: text, sender: Sender.user));
      _isTyping = true;
      _inputEnabled = false;
    });
    _textController.clear();
    _scrollToBottom();

    // Typing delay 700–1800ms
    final delay = 700 + _rand.nextInt(1100);
    Future.delayed(Duration(milliseconds: delay), () {
      if (!mounted) return;
      final reply = _engine.generateReply(text);
      setState(() {
        _isTyping = false;
        _messages.add(Message(text: reply, sender: Sender.bot));
        _inputEnabled = true;
      });
      _scrollToBottom();
      _focusNode.requestFocus();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? _emptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) => ChatBubble(message: _messages[i]),
                    ),
            ),
            if (_isTyping) const TypingIndicator(),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF111128),
      elevation: 0,
      centerTitle: false,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFF1E1E40), width: 1),
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C63FF).withOpacity(0.45),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Center(
              child: Text('ر', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'رفيق',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: 0.3),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(color: Color(0xFF4CD964), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'متصل الآن',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11.5),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Colors.white.withOpacity(0.6)),
          color: const Color(0xFF1A1A2E),
          onSelected: (val) {
            if (val == 'clear') {
              setState(() {
                _messages.clear();
                _messages.add(Message(
                  text: 'محادثة جديدة! 🌟 أنا هنا وبسمعك، قولي ايه اللي في بالك؟',
                  sender: Sender.bot,
                ));
              });
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.refresh_rounded, color: Color(0xFF6C63FF), size: 18),
                  SizedBox(width: 10),
                  Text('محادثة جديدة', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
              ),
              boxShadow: [
                BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.4), blurRadius: 20),
              ],
            ),
            child: const Center(
              child: Text('ر', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 18),
          Text('رفيق', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('صاحبك الافتراضي الوفي', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF111128),
        border: Border(top: BorderSide(color: Color(0xFF1E1E40), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 46, maxHeight: 120),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _inputEnabled
                        ? const Color(0xFF6C63FF).withOpacity(0.3)
                        : const Color(0xFF6C63FF).withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  enabled: _inputEnabled,
                  style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
                  textDirection: TextDirection.rtl,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالة...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.28), fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _inputEnabled ? _sendMessage : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46, height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _inputEnabled
                      ? const LinearGradient(
                          colors: [Color(0xFF7B74FF), Color(0xFF9B59B6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: _inputEnabled ? null : const Color(0xFF1A1A2E),
                  boxShadow: _inputEnabled
                      ? [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.45), blurRadius: 12, offset: const Offset(0, 4))]
                      : null,
                ),
                child: Icon(
                  Icons.send_rounded,
                  color: _inputEnabled ? Colors.white : Colors.white24,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
