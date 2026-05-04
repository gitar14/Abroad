import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/tools_provider.dart';
import '../../services/local/database_helper.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _controller = TextEditingController();
  List<Map<String, String>> _messages = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final history = await DatabaseHelper.instance.getChatHistory();
    if (!mounted) return;
    setState(() {
      _messages = history.isEmpty
          ? [
              {
                'role': 'ai',
                'message':
                    'Hi! I am Lexie. Ask me about scholarships, IELTS, universities, visas, or living cost.',
              }
            ]
          : history;
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;
    final previousMessages = _messages;
    _controller.clear();
    setState(() {
      _isLoading = true;
      _messages = [
        ..._messages,
        {'role': 'user', 'message': text}
      ];
    });
    await DatabaseHelper.instance
        .insertChatMessage(message: text, role: 'user');

    final answer = await ref.read(aiAdvisorServiceProvider).ask(
          text,
          history: previousMessages
              .map((item) => Map<String, String>.from(item))
              .toList(),
        );
    await DatabaseHelper.instance
        .insertChatMessage(message: answer, role: 'ai');
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _messages = [
        ..._messages,
        {'role': 'ai', 'message': answer}
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 86,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF0F6FB),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 2))
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon:
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFD9ECFF),
                    child: Icon(Icons.smart_toy_outlined,
                        color: Color(0xFF3D82E6)),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Lexie AI Advisor',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isLoading && index == _messages.length) {
                    return const _Bubble(
                        text: 'Lexie is thinking...', alignRight: false);
                  }
                  final message = _messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _Bubble(
                      text: message['message'] ?? '',
                      alignRight: message['role'] == 'user',
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Container(
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF6FF),
                    borderRadius: BorderRadius.circular(24)),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Ask about IELTS, budget, major...',
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    IconButton(
                      onPressed: _isLoading ? null : _send,
                      icon: const Icon(Icons.send_rounded,
                          color: Color(0xFF3D82E6)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.alignRight});
  final String text;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final color =
        alignRight ? const Color(0xFF3D82E6) : const Color(0xFFEAF4FD);
    final textColor = alignRight ? Colors.white : const Color(0xFF131313);
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 286),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(12)),
        child: Text(text,
            style: TextStyle(fontSize: 12, height: 1.35, color: textColor)),
      ),
    );
  }
}
