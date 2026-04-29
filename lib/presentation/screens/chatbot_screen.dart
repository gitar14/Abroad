import 'package:flutter/material.dart';

class ChatbotScreen extends StatelessWidget {
  const ChatbotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 93,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF0F6FB),
                boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: const Row(
                children: [
                  Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  SizedBox(width: 10),
                  CircleAvatar(radius: 20, child: Icon(Icons.smart_toy_outlined)),
                  SizedBox(width: 10),
                  Text('Lexie AI Bot', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                children: const [
                  _Bubble(
                    text: 'Hi! I\'m Lexie, your study buddy. Let\'s ace your journey together!',
                    alignRight: false,
                  ),
                  SizedBox(height: 10),
                  _Bubble(
                    text: 'How can I improve my IELTS reading score?',
                    alignRight: true,
                  ),
                  SizedBox(height: 10),
                  _Bubble(
                    text: 'Know question types, skim then scan, build vocabulary, and practice timed tests consistently.',
                    alignRight: false,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Container(
                height: 50,
                decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(24)),
                child: const Row(
                  children: [
                    SizedBox(width: 16),
                    Expanded(child: Text('Send message', style: TextStyle(fontSize: 13))),
                    Icon(Icons.mic_none_rounded),
                    SizedBox(width: 8),
                    Icon(Icons.add),
                    SizedBox(width: 14),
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
    final color = alignRight ? const Color(0xFF0E79C9) : const Color(0xFFEAF4FD);
    final textColor = alignRight ? Colors.white : const Color(0xFF131313);
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 256),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(fontSize: 12, height: 1.35, color: textColor)),
      ),
    );
  }
}

