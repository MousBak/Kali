// KALI — Coach AI Chat Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/features/home/providers/dashboard_providers.dart';

// ─── Message Model ─────────────────────────────────────────────────────────────
class _Message {
  final String role; // "user" | "assistant"
  final String content;
  final DateTime time;
  final bool isLoading;

  const _Message({
    required this.role,
    required this.content,
    required this.time,
    this.isLoading = false,
  });
}

// ─── Quick Prompts ─────────────────────────────────────────────────────────────
const _quickPrompts = [
  ('🍳', 'Idée repas rapide'),
  ('💪', 'Optimiser mes protéines'),
  ('📊', 'Analyser ma journée'),
  ('🌙', 'Repas léger ce soir'),
  ('⚡', 'Snack pré-entraînement'),
  ('💧', 'Hydratation optimale'),
];

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen>
    with TickerProviderStateMixin {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_Message> _messages = [];
  bool _isTyping = false;
  late AnimationController _typingController;

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    // Welcome message
    Future.microtask(() => setState(() {
      _messages.add(_Message(
        role: 'assistant',
        content: '👋 Bonjour ! Je suis **KALI Coach**, votre assistant nutritionnel IA.\n\nJe connais votre profil et vos macros du jour. Comment puis-je vous aider ?',
        time: DateTime.now(),
      ));
    }));
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _typingController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _isTyping) return;
    _inputController.clear();

    // Add user message
    final userMsg = _Message(role: 'user', content: text.trim(), time: DateTime.now());
    setState(() {
      _messages.add(userMsg);
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final client = ref.read(apiClientProvider);

      // Build history (exclude loading messages)
      final history = _messages
          .where((m) => !m.isLoading)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final response = await client.post('/coach/chat', data: {
        'message': text.trim(),
        'history': history,
      });

      final responseData = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{}; 
      final reply = responseData['reply'] as String? ?? '...';

      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(_Message(role: 'assistant', content: reply, time: DateTime.now()));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(_Message(
            role: 'assistant',
            content: '⚠️ Connexion momentanément indisponible. Réessayez dans quelques instants.',
            time: DateTime.now(),
          ));
        });
        _scrollToBottom();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      body: SafeArea(
        child: Column(children: [
          _buildHeader(mode),
          Expanded(
            child: _messages.isEmpty
              ? _buildEmptyState(mode)
              : _buildMessageList(mode),
          ),
          if (!_isTyping && _messages.length <= 1)
            _buildQuickPrompts(mode),
          _buildInputBar(mode),
        ]),
      ),
    );
  }

  // ─── Header ──────────────────────────────────────────────────────────────────
  Widget _buildHeader(DualMode mode) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: KaliColors.background(mode),
        border: Border(bottom: BorderSide(color: KaliColors.border.withOpacity(0.4))),
      ),
      child: Row(children: [
        // AI Avatar
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            gradient: KaliColors.gradient(mode),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Text('🤖', style: TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('KALI Coach', style: GoogleFonts.outfit(
            fontSize: 16, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
          )),
          Row(children: [
            Container(
              width: 7, height: 7,
              decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text('IA active · Contexte chargé', style: TextStyle(
              fontSize: 11, color: KaliColors.textSecondary(mode),
            )),
          ]),
        ])),
        // Clear button
        if (_messages.length > 1)
          IconButton(
            onPressed: () => setState(() => _messages.clear()),
            icon: Icon(Icons.restart_alt, color: KaliColors.textSecondary(mode), size: 20),
            tooltip: 'Nouvelle conversation',
          ),
      ]),
    );
  }

  // ─── Messages List ────────────────────────────────────────────────────────────
  Widget _buildMessageList(DualMode mode) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (ctx, i) {
        if (_isTyping && i == _messages.length) {
          return _TypingIndicator(controller: _typingController, mode: mode);
        }
        final msg = _messages[i];
        return _MessageBubble(message: msg, mode: mode);
      },
    );
  }

  // ─── Quick Prompts ────────────────────────────────────────────────────────────
  Widget _buildQuickPrompts(DualMode mode) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Suggestions rapides', style: TextStyle(
          fontSize: 11, color: KaliColors.textSecondary(mode), fontWeight: FontWeight.w500,
        )),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 6, children: _quickPrompts.map((p) =>
          GestureDetector(
            onTap: () => _sendMessage(p.$2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: KaliColors.surface(mode),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: KaliColors.border),
              ),
              child: Text('${p.$1} ${p.$2}', style: TextStyle(
                fontSize: 12, color: KaliColors.text(mode), fontWeight: FontWeight.w500,
              )),
            ),
          )
        ).toList()),
      ]),
    );
  }

  // ─── Input Bar ────────────────────────────────────────────────────────────────
  Widget _buildInputBar(DualMode mode) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: KaliColors.background(mode),
        border: Border(top: BorderSide(color: KaliColors.border.withOpacity(0.4))),
      ),
      child: Row(children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: KaliColors.surface(mode),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: KaliColors.border),
            ),
            child: TextField(
              controller: _inputController,
              style: TextStyle(color: KaliColors.text(mode), fontSize: 14),
              maxLines: 4,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Posez votre question...',
                hintStyle: TextStyle(color: KaliColors.textSecondary(mode).withOpacity(0.5), fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onSubmitted: _isTyping ? null : _sendMessage,
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: Material(
            color: _isTyping ? KaliColors.border : KaliColors.primary(mode),
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: _isTyping ? null : () => _sendMessage(_inputController.text),
              child: Container(
                width: 44, height: 44,
                alignment: Alignment.center,
                child: _isTyping
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────────
  Widget _buildEmptyState(DualMode mode) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('🤖', style: const TextStyle(fontSize: 64)),
      const SizedBox(height: 16),
      Text('KALI Coach', style: GoogleFonts.outfit(
        fontSize: 22, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
      )),
      const SizedBox(height: 8),
      Text('Votre assistant nutritionnel IA personnalisé', style: TextStyle(
        color: KaliColors.textSecondary(mode), fontSize: 14,
      )),
    ]));
  }
}

// ─── Message Bubble ────────────────────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final _Message message;
  final DualMode mode;
  const _MessageBubble({required this.message, required this.mode});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                gradient: KaliColors.gradient(mode),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('🤖', style: TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: 80,
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                  ? KaliColors.primary(mode)
                  : KaliColors.surface(mode),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: isUser ? null : Border.all(color: KaliColors.border.withOpacity(0.5)),
              ),
              child: _buildContent(context, isUser),
            ),
            ), // end ConstrainedBox
          ),
          if (isUser) const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isUser) {
    // Parse simple markdown: **bold** and bullet points
    final textColor = isUser ? Colors.white : KaliColors.text(mode);
    final secondaryColor = isUser ? Colors.white70 : KaliColors.textSecondary(mode);

    final lines = message.content.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        if (line.isEmpty) return const SizedBox(height: 4);

        // Bullet point
        if (line.startsWith('- ') || line.startsWith('• ')) {
          return Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('• ', style: TextStyle(color: isUser ? Colors.white70 : KaliColors.primary(mode), fontWeight: FontWeight.bold)),
              Expanded(child: _inlineText(line.substring(2), textColor, secondaryColor)),
            ]),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(top: 2),
          child: _inlineText(line, textColor, secondaryColor),
        );
      }).toList(),
    );
  }

  Widget _inlineText(String text, Color main, Color secondary) {
    // Handle **bold** inline
    final spans = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*');
    int last = 0;
    for (final match in regex.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ));
      last = match.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));

    return RichText(text: TextSpan(
      style: TextStyle(fontSize: 14, color: main, height: 1.4),
      children: spans,
    ));
  }
}

// ─── Typing Indicator ─────────────────────────────────────────────────────────
class _TypingIndicator extends StatelessWidget {
  final AnimationController controller;
  final DualMode mode;
  const _TypingIndicator({required this.controller, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(
            gradient: KaliColors.gradient(mode),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(child: Text('🤖', style: TextStyle(fontSize: 14))),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: KaliColors.surface(mode),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16), topRight: Radius.circular(16),
              bottomLeft: Radius.circular(4), bottomRight: Radius.circular(16),
            ),
            border: Border.all(color: KaliColors.border.withOpacity(0.5)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) =>
            AnimatedBuilder(
              animation: controller,
              builder: (_, __) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 7, height: 7,
                decoration: BoxDecoration(
                  color: KaliColors.primary(mode).withOpacity(
                    (controller.value + i * 0.33) % 1.0 > 0.5 ? 1.0 : 0.3,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          )),
        ),
      ]),
    );
  }
}
