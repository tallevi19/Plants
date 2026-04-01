import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/diary_entry.dart';
import '../../core/services/gemini_service.dart';
import '../../core/services/storage_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isInitializing = true;

  static const String _welcomeId = 'welcome_msg';

  static const List<String> _suggestions = [
    'כיצד להשקות?',
    'למה העלים צהובים?',
    'מתי להדיש?',
    'כיצד למנוע מחלות?',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final history = await StorageService.getChatHistory();
    if (mounted) {
      setState(() {
        if (history.isEmpty) {
          // Insert the welcome message in memory only (not persisted)
          _messages = [
            ChatMessage(
              id: _welcomeId,
              content: AppStrings.chatWelcome,
              isUser: false,
              timestamp: DateTime.now(),
            ),
          ];
        } else {
          _messages = history;
        }
        _isInitializing = false;
      });
    }
  }

  bool get _showSuggestions =>
      _messages.length == 1 && _messages.first.id == _welcomeId;

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    _inputController.clear();
    _inputFocusNode.unfocus();

    final userMsg = ChatMessage(
      id: const Uuid().v4(),
      content: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      // Remove the welcome-only sentinel if still present
      if (_messages.length == 1 && _messages.first.id == _welcomeId) {
        _messages = [_messages.first, userMsg];
      } else {
        _messages = [..._messages, userMsg];
      }
      _isLoading = true;
    });

    _scrollToBottom();

    // Persist user message (skip the welcome sentinel)
    await StorageService.saveChatMessage(userMsg);

    // Build conversation history for Gemini (exclude welcome sentinel)
    final history = _messages
        .where((m) => m.id != _welcomeId)
        .where((m) => m.id != userMsg.id)
        .map((m) => {
              'role': m.isUser ? 'user' : 'model',
              'content': m.content,
            })
        .toList();

    String responseText;
    if (!GeminiService.isConfigured) {
      responseText =
          'אני עוזר הצמחים שלך! נראה שמפתח ה-API לא מוגדר עדיין. הוסף את מפתח ה-API של Gemini כדי לקבל תשובות אמיתיות.';
    } else {
      try {
        responseText =
            await GeminiService.chatWithAssistant(trimmed, history);
      } catch (_) {
        responseText = AppStrings.chatError;
      }
    }

    final aiMsg = ChatMessage(
      id: const Uuid().v4(),
      content: responseText,
      isUser: false,
      timestamp: DateTime.now(),
    );

    await StorageService.saveChatMessage(aiMsg);

    if (mounted) {
      setState(() {
        _messages = [..._messages, aiMsg];
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _clearChat() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(AppStrings.clearChat, style: AppTextStyles.headlineSmall),
          content: Text('האם לנקות את כל השיחה?',
              style: AppTextStyles.bodyMedium),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(AppStrings.cancel,
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(AppStrings.yes,
                  style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.error, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await StorageService.clearChatHistory();
      if (mounted) {
        setState(() {
          _messages = [
            ChatMessage(
              id: _welcomeId,
              content: AppStrings.chatWelcome,
              isUser: false,
              timestamp: DateTime.now(),
            ),
          ];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.chatCleared,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: Colors.white)),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          elevation: 0,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🌿', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 10),
              Text(AppStrings.chatTitle, style: AppTextStyles.appBarTitle),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
              tooltip: AppStrings.clearChat,
              onPressed: _clearChat,
            ),
          ],
        ),
        body: Column(
          children: [
            // Messages list
            Expanded(
              child: _isInitializing
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      itemCount:
                          _messages.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        // Loading bubble at the "top" of the reversed list
                        if (_isLoading && index == 0) {
                          return const _TypingBubble();
                        }
                        final adjustedIndex =
                            _isLoading ? index - 1 : index;
                        final msg = _messages[
                            _messages.length - 1 - adjustedIndex];
                        return _MessageBubble(message: msg);
                      },
                    ),
            ),

            // Suggestions (only when chat is empty / just welcome msg)
            if (_showSuggestions && !_isInitializing)
              _buildSuggestions(),

            // Input bar
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _suggestions.map((s) {
            return Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: GestureDetector(
                onTap: () => _sendMessage(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: Text(
                    s,
                    style: AppTextStyles.chipText,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: AppColors.cardBackground,
      padding: EdgeInsetsDirectional.fromSTEB(
        12,
        10,
        12,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        children: [
          // Send button
          GestureDetector(
            onTap: () => _sendMessage(_inputController.text),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _isLoading
                    ? AppColors.textHint
                    : AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: _isLoading
                    ? []
                    : [
                        const BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Text input
          Expanded(
            child: TextField(
              controller: _inputController,
              focusNode: _inputFocusNode,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.bodyMedium,
              maxLines: 4,
              minLines: 1,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
              decoration: InputDecoration(
                hintText: AppStrings.typeMessage,
                hintStyle: AppTextStyles.hint,
                hintTextDirection: TextDirection.rtl,
                filled: true,
                fillColor: AppColors.inputBackground,
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                    16, 12, 16, 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide:
                      const BorderSide(color: AppColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(
                      color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Message Bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final time =
        '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        // In RTL, user messages align to start (right) and AI to end (left)
        mainAxisAlignment:
            isUser ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            // AI avatar
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsetsDirectional.only(start: 8),
              decoration: BoxDecoration(
                color: AppColors.chipBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.chipBorder),
              ),
              child: const Center(
                child: Text('🌿', style: TextStyle(fontSize: 15)),
              ),
            ),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser
                        ? AppColors.primary
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.only(
                      topStart: const Radius.circular(18),
                      topEnd: const Radius.circular(18),
                      bottomStart: isUser
                          ? Radius.zero
                          : const Radius.circular(18),
                      bottomEnd: isUser
                          ? const Radius.circular(18)
                          : Radius.zero,
                    ),
                    border: isUser
                        ? null
                        : Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    message.content,
                    style: isUser
                        ? AppTextStyles.chatMessageBubble
                        : AppTextStyles.chatMessage,
                    textDirection: TextDirection.rtl,
                  ),
                ),
                const SizedBox(height: 3),
                Padding(
                  padding:
                      const EdgeInsetsDirectional.only(start: 4, end: 4),
                  child: Text(
                    time,
                    style: AppTextStyles.labelSmall,
                  ),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            // User avatar
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsetsDirectional.only(end: 8),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 18),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Typing / Loading Bubble ───────────────────────────────────────────────────

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _dot1;
  late Animation<double> _dot2;
  late Animation<double> _dot3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _dot1 = _buildDotAnimation(0.0);
    _dot2 = _buildDotAnimation(0.2);
    _dot3 = _buildDotAnimation(0.4);
  }

  Animation<double> _buildDotAnimation(double offset) {
    return TweenSequence([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: -6.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 30),
      TweenSequenceItem(
          tween: Tween(begin: -6.0, end: 0.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 30),
      TweenSequenceItem(
          tween: ConstantTween(0.0),
          weight: 40),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(offset, offset + 0.6, curve: Curves.linear),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsetsDirectional.only(start: 8),
            decoration: BoxDecoration(
              color: AppColors.chipBackground,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.chipBorder),
            ),
            child: const Center(
              child: Text('🌿', style: TextStyle(fontSize: 15)),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: const BorderRadius.only(
                topStart: Radius.circular(18),
                topEnd: Radius.circular(18),
                bottomStart: Radius.circular(18),
              ),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Dot(offset: _dot1.value),
                    const SizedBox(width: 5),
                    _Dot(offset: _dot2.value),
                    const SizedBox(width: 5),
                    _Dot(offset: _dot3.value),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final double offset;

  const _Dot({required this.offset});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, offset),
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: AppColors.textHint,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
