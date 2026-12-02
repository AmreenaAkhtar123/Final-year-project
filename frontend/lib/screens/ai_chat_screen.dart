import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';
import '../core/config/api_config.dart';

import '../core/constants/app_colors.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;

  String? _previousInteractionId;

  final String _apiUrl = ApiConfig.chatUrl;

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text:
      'Hi! I’m MindMate. I’m here to listen and support you. How are you feeling today?',
      isUser: false,
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOGIC (unchanged)
  // ==========================================================

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();

    if (text.isEmpty || _isLoading) {
      return;
    }

    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          isUser: true,
        ),
      );

      _messageController.clear();
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final request = http.Request(
        'POST',
        Uri.parse(_apiUrl),
      );

      request.headers['Content-Type'] = 'application/json';

      request.body = jsonEncode({
        'message': text,
        'previousInteractionId': _previousInteractionId,
      });

      final response = await request.send();

      if (!mounted) {
        return;
      }

      if (response.statusCode != 200) {
        setState(() {
          _messages.add(
            const _ChatMessage(
              text:
              'I’m having trouble connecting right now. Please try again in a moment.',
              isUser: false,
            ),
          );

          _isLoading = false;
        });

        return;
      }

      String buffer = '';
      String currentReply = '';
      int? aiMessageIndex;

      await for (final chunk in response.stream.transform(utf8.decoder)) {
        if (!mounted) {
          return;
        }

        buffer += chunk;

        while (buffer.contains('\n')) {
          final newlineIndex = buffer.indexOf('\n');

          final line = buffer.substring(0, newlineIndex).trim();

          buffer = buffer.substring(newlineIndex + 1);

          if (line.isEmpty) {
            continue;
          }

          try {
            final data = jsonDecode(line);

            final type = data['type'];

            // Conversation history ID
            if (type == 'interaction_id') {
              final interactionId = data['interactionId'];

              if (interactionId is String && interactionId.isNotEmpty) {
                _previousInteractionId = interactionId;

                debugPrint(
                  'Saved interaction ID: $_previousInteractionId',
                );
              }
            }

            // Streaming AI text
            else if (type == 'text') {
              final streamedText = data['text'];

              if (streamedText is! String || streamedText.isEmpty) {
                continue;
              }

              currentReply += streamedText;

              if (aiMessageIndex == null) {
                setState(() {
                  _messages.add(
                    _ChatMessage(
                      text: currentReply,
                      isUser: false,
                    ),
                  );

                  aiMessageIndex = _messages.length - 1;

                  _isLoading = false;
                });
              } else {
                setState(() {
                  _messages[aiMessageIndex!] = _ChatMessage(
                    text: currentReply,
                    isUser: false,
                  );
                });
              }

              _scrollToBottom();
            }

            // Gemini finished
            else if (type == 'done') {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
            }

            // Backend / Gemini error
            else if (type == 'error') {
              if (mounted) {
                setState(() {
                  _messages.add(
                    const _ChatMessage(
                      text:
                      'I’m having trouble getting a response right now. Please try again.',
                      isUser: false,
                    ),
                  );

                  _isLoading = false;
                });
              }
            }
          } catch (error) {
            debugPrint('JSON parsing error: $error');
            debugPrint('Problematic line: $line');
          }
        }
      }

      // Handle anything remaining in the buffer
      final remainingLine = buffer.trim();

      if (remainingLine.isNotEmpty) {
        try {
          final data = jsonDecode(remainingLine);

          final type = data['type'];

          if (type == 'interaction_id') {
            final interactionId = data['interactionId'];

            if (interactionId is String && interactionId.isNotEmpty) {
              _previousInteractionId = interactionId;

              debugPrint(
                'Saved final interaction ID: $_previousInteractionId',
              );
            }
          }

          if (type == 'text') {
            final streamedText = data['text'];

            if (streamedText is String && streamedText.isNotEmpty) {
              currentReply += streamedText;

              if (aiMessageIndex == null) {
                setState(() {
                  _messages.add(
                    _ChatMessage(
                      text: currentReply,
                      isUser: false,
                    ),
                  );

                  aiMessageIndex = _messages.length - 1;
                });
              } else {
                setState(() {
                  _messages[aiMessageIndex!] = _ChatMessage(
                    text: currentReply,
                    isUser: false,
                  );
                });
              }
            }
          }
        } catch (error) {
          debugPrint('Final JSON parsing error: $error');
        }
      }

      // Only show an error if Gemini sent no text
      if (mounted) {
        if (currentReply.trim().isEmpty) {
          setState(() {
            _messages.add(
              const _ChatMessage(
                text: 'I didn’t receive a response. Please try again.',
                isUser: false,
              ),
            );
          });
        }

        setState(() {
          _isLoading = false;
        });
      }

      _scrollToBottom();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _messages.add(
          const _ChatMessage(
            text:
            'I couldn’t connect to MindMate right now. Please make sure the backend is running and try again.',
            isUser: false,
          ),
        );

        _isLoading = false;
      });

      debugPrint('AI Chat Streaming Error: $error');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _useSuggestion(String text) {
    _messageController.text = text;

    _messageController.selection = TextSelection.fromPosition(
      TextPosition(offset: _messageController.text.length),
    );
  }

  void _startNewChat() {
    if (_isLoading) {
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Start a new chat?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Your current conversation will be cleared and '
                'MindMate will start a fresh conversation.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.7),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                setState(() {
                  _messages.clear();

                  _messages.add(
                    const _ChatMessage(
                      text:
                      'Hi! I’m MindMate. I’m here to listen and support you. How are you feeling today?',
                      isUser: false,
                    ),
                  );

                  _previousInteractionId = null;
                  _messageController.clear();
                });

                if (_scrollController.hasClients) {
                  _scrollController.jumpTo(0);
                }
              },
              child: const Text(
                'New Chat',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showInfo() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'About MindMate AI',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'MindMate is designed to provide supportive conversations '
                'and wellbeing guidance. It is not a replacement for a '
                'qualified mental health professional or emergency service.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.7),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Got it',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            return _buildChatArea(wide: wide);
          },
        ),
      ),
    );
  }


  // ==========================================================
  // CHAT AREA
  // ==========================================================

  Widget _buildChatArea({required bool wide}) {
    final hPad = wide ? 40.0 : 16.0;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                wide ? 26 : 14,
                hPad,
                wide ? 16 : 12,
              ),
              child: _buildTopBar(wide: wide),
            ),
            Container(
              height: 1.5,
              margin: EdgeInsets.symmetric(horizontal: hPad),
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final available = constraints.maxWidth - (hPad * 2) - 40;
                  final maxBubble =
                  (available * (wide ? 0.78 : 0.86)).clamp(200.0, 640.0);

                  return ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 12),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isLoading && index == _messages.length) {
                        return _buildTypingIndicator();
                      }

                      return _buildMessageBubble(
                        _messages[index],
                        maxBubble,
                      );
                    },
                  );
                },
              ),
            ),
            _buildSuggestions(hPad),
            _buildInputArea(wide: wide, hPad: hPad),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // TOP BAR
  // ==========================================================


  Widget _squareAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
    double size = 44,
    double iconSize = 20,
  }) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: onTap == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderMint),
              ),
              child: Icon(
                icon,
                color: onTap == null
                    ? AppColors.navy.withValues(alpha: 0.3)
                    : AppColors.navy,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _botAvatar(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Icon(
        Icons.smart_toy_outlined,
        color: AppColors.mint,
        size: size * 0.54,
      ),
    );
  }


  Widget _buildTopBar({required bool wide}) {
    if (!wide) {
      return Row(
        children: [
          _squareAction(
            icon: Icons.arrow_back_ios_new_rounded,
            tooltip: 'Back',
            size: 40,
            iconSize: 18,
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
          const SizedBox(width: 8),
          _botAvatar(38),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'MindMate',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.mint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'AI Companion · Online',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.55),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _squareAction(
            icon: Icons.refresh_rounded,
            tooltip: 'New chat',
            size: 40,
            iconSize: 19,
            onTap: _isLoading ? null : _startNewChat,
          ),
          const SizedBox(width: 6),
          _squareAction(
            icon: Icons.info_outline_rounded,
            tooltip: 'About MindMate',
            size: 40,
            iconSize: 19,
            onTap: _showInfo,
          ),
        ],
      );
    }

    // Keep the existing desktop header.
    return Row(
      children: [
        _squareAction(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: 'Back',
          onTap: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
        const SizedBox(width: 12),
        _botAvatar(46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MindMate',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.mint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'AI Companion · Online',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.55),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: MouseRegion(
            cursor: _isLoading
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _startNewChat,
              icon: const Icon(Icons.add_comment_outlined, size: 17),
              label: const Text(
                'New chat',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                backgroundColor: Colors.white,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                side: const BorderSide(color: AppColors.borderMint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
        _squareAction(
          icon: Icons.info_outline_rounded,
          tooltip: 'About MindMate',
          onTap: _showInfo,
        ),
      ],
    );
  }


  // ==========================================================
  // MESSAGES
  // ==========================================================

  Widget _buildMessageBubble(_ChatMessage message, double maxWidth) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            _botAvatar(34),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: isUser ? AppColors.navy : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isUser ? 20 : 6),
                    bottomRight: Radius.circular(isUser ? 6 : 20),
                  ),
                  border: isUser
                      ? null
                      : Border.all(color: AppColors.borderMint),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy
                          .withValues(alpha: isUser ? 0.10 : 0.03),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: isUser
                    ? Text(
                  message.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                )
                    : MarkdownBody(
                  data: message.text,
                  selectable: true,
                  styleSheet: _markdownStyle(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  MarkdownStyleSheet _markdownStyle() {
    const base = TextStyle(
      color: AppColors.navy,
      fontSize: 14,
      height: 1.5,
    );

    return MarkdownStyleSheet(
      p: base,
      strong: base.copyWith(fontWeight: FontWeight.w800),
      em: base.copyWith(fontStyle: FontStyle.italic),
      listBullet: base,
      h1: base.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
      h2: base.copyWith(fontSize: 16.5, fontWeight: FontWeight.w800),
      h3: base.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
      a: base.copyWith(
        color: AppColors.mint,
        decoration: TextDecoration.underline,
      ),
      code: base.copyWith(
        fontFamily: 'monospace',
        fontSize: 12.5,
        backgroundColor: AppColors.lightMint,
      ),
      codeblockDecoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(12),
      ),
      blockquote: base.copyWith(
        color: AppColors.navy.withValues(alpha: 0.7),
      ),
      blockquoteDecoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          left: BorderSide(color: AppColors.mint, width: 3),
        ),
      ),
      blockSpacing: 8,
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _botAvatar(34),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(20),
              ),
              border: Border.all(color: AppColors.borderMint),
            ),
            child: const _TypingDots(),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SUGGESTIONS + COMPOSER
  // ==========================================================

  Widget _buildSuggestions(double hPad) {
    final suggestions = [
      ('I feel stressed', Icons.bolt_rounded),
      ('I feel anxious', Icons.air_rounded),
      ('I need someone to talk to', Icons.forum_outlined),
    ];

    return SizedBox(
      height: 54,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 7),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final item = suggestions[index];

          return MouseRegion(
            cursor: _isLoading
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : () => _useSuggestion(item.$1),
              icon: Icon(item.$2, size: 15, color: AppColors.mint),
              label: Text(
                item.$1,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.borderMint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputArea({required bool wide, required double hPad}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 6, hPad, wide ? 22 : 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderMint),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.04),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.newline,
                    enabled: !_isLoading,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 14,
                      height: 1.45,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Write a message...',
                      hintStyle: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.38),
                        fontSize: 14,
                      ),
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding:
                      const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                MouseRegion(
                  cursor: _isLoading
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.click,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color:
                      _isLoading ? AppColors.borderMint : AppColors.mint,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: IconButton(
                      onPressed: _isLoading ? null : _sendMessage,
                      icon: _isLoading
                          ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                color: AppColors.navy.withValues(alpha: 0.38),
                size: 13,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'MindMate offers supportive guidance, not professional care.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.45),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({
    required this.text,
    required this.isUser,
  });
}

// ============================================================
// TYPING DOTS
// ============================================================

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_controller.value + i * 0.18) % 1.0;
            final v = (math.sin(t * 2 * math.pi) + 1) / 2;

            return Container(
              width: 8,
              height: 8,
              margin: EdgeInsets.only(right: i == 2 ? 0 : 5),
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.3 + 0.7 * v),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}