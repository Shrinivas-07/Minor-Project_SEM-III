import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../models/user_profile.dart';
import '../services/mentor_prompts.dart';
import '../state/app_state.dart';
import '../widgets/formatted_ai_message.dart';
import '../widgets/link_launcher.dart';

class MentorScreen extends StatefulWidget {
  const MentorScreen({super.key});

  @override
  State<MentorScreen> createState() => _MentorScreenState();
}

class _MentorScreenState extends State<MentorScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<ChatMessage> _messages = [];
  String? _selectedCareerId;
  bool _sending = false;
  bool _greeted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (!_greeted) {
      _greeted = true;
      _selectedCareerId = state.advisorFocusCareerId;
      final name = state.user?.fullName;
      _messages.add(
        ChatMessage(
          role: 'assistant',
          content:
              'Hello${name != null && name.isNotEmpty ? ', $name' : ''}. Welcome to ClearPath Career Advisory.\n\nYou can pick any Focus Career above and my suggested questions will adapt instantly to that role\'s syllabus, entrance exams, and salary trajectory.',
          timestamp: DateTime.now(),
        ),
      );
    } else if (state.advisorFocusCareerId != null &&
        state.advisorFocusCareerId != _selectedCareerId) {
      _applyCareerFocus(state, state.advisorFocusCareerId);
    }
  }

  void _applyCareerFocus(AppState state, String? careerId) {
    setState(() {
      _selectedCareerId = careerId;
    });
    state.setAdvisorFocusCareerId(careerId);

    final chosen = state.repository.findCareerById(careerId);
    if (chosen != null) {
      setState(() {
        _messages.add(
          ChatMessage(
            role: 'assistant',
            content:
                'Switched advisory focus to **${chosen.name}** (${chosen.category}).\n\nI have updated the suggested questions below for this career track (${chosen.averageSalaryInr}). Tap any prompt chip or type your question.',
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _send(AppState state, [String? overrideText]) async {
    final text = (overrideText ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    if (overrideText == null) _inputCtrl.clear();

    setState(() {
      _messages.add(
        ChatMessage(role: 'user', content: text, timestamp: DateTime.now()),
      );
      _sending = true;
    });
    _scrollToBottom();

    final focusCareer = state.repository.findCareerById(_selectedCareerId);
    try {
      final reply = await state.askAdvisor(
        message: text,
        careerContext: focusCareer,
        history: _messages,
      );
      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(
              role: 'assistant',
              content: reply,
              timestamp: DateTime.now(),
            ),
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  Future<void> _pickFocusCareer(AppState state) async {
    final chosen = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CareerPickerSheet(
        careers: state.careers,
        selectedId: _selectedCareerId,
      ),
    );
    if (chosen != null) {
      _applyCareerFocus(state, chosen.isEmpty ? null : chosen);
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final selectedCareer = state.repository.findCareerById(_selectedCareerId);
    final suggested = MentorPrompts.getSuggestedQuestions(
      career: selectedCareer,
      topAssessedCareers: state.lastAssessment?.topCareers ?? const [],
    );

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        title: const Text('AI Career Advisor'),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: () {
              setState(() {
                _messages.clear();
                _messages.add(
                  ChatMessage(
                    role: 'assistant',
                    content:
                        'Conversation cleared. Choose any career focus above or ask your question directly.',
                  ),
                );
              });
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Focus Career Bar
          Container(
            color: AppTheme.bgSurface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: InkWell(
              onTap: () => _pickFocusCareer(state),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selectedCareer != null
                      ? AppTheme.brandBlueSoft
                      : AppTheme.bgMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selectedCareer != null
                        ? AppTheme.brandBlue.withValues(alpha: 0.3)
                        : AppTheme.borderSubtle,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.track_changes_rounded,
                      size: 18,
                      color: AppTheme.brandBlue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ADVISORY CAREER FOCUS',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                          Text(
                            selectedCareer != null
                                ? '${selectedCareer.name} (${selectedCareer.category})'
                                : 'All Career Domains (Tap to focus a specific career)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1),

          // Chat Messages
          Expanded(
            child: ListView.separated(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              physics: const BouncingScrollPhysics(),
              itemCount: _messages.length + (_sending ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                if (_sending && idx == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Card(
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Analyzing career pathway...',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final msg = _messages[idx];
                final isUser = msg.role == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.86,
                    ),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser ? AppTheme.inkPrimary : AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: isUser
                          ? null
                          : Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isUser)
                          Text(
                            msg.content,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: Colors.white,
                            ),
                          )
                        else ...[
                          FormattedAiMessage(content: msg.content),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () => LinkLauncher.copyText(
                                context,
                                msg.content,
                                label: 'Advice copied!',
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: AppTheme.inkMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Dynamic Career-Aware Suggested Questions Strip
          Container(
            color: AppTheme.bgSurface,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    selectedCareer != null
                        ? 'SUGGESTED FOR ${selectedCareer.name.toUpperCase()}'
                        : 'SUGGESTED QUESTIONS',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: AppTheme.brandBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: suggested.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final prompt = suggested[idx];
                      return ActionChip(
                        backgroundColor: AppTheme.bgMuted,
                        side: const BorderSide(color: AppTheme.borderSubtle),
                        label: Text(
                          prompt,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        onPressed: () => _send(state, prompt),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(state),
                          decoration: const InputDecoration(
                            hintText: 'Ask about exams, degrees, salaries...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sending ? null : () => _send(state),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.inkPrimary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CareerPickerSheet extends StatefulWidget {
  const _CareerPickerSheet({
    required this.careers,
    required this.selectedId,
  });

  final List<Career> careers;
  final String? selectedId;

  @override
  State<_CareerPickerSheet> createState() => _CareerPickerSheetState();
}

class _CareerPickerSheetState extends State<_CareerPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.careers
        .where(
          (c) =>
              _query.isEmpty ||
              c.name.toLowerCase().contains(_query.toLowerCase()) ||
              c.category.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Filter 82 career tracks...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.all_inclusive_rounded),
            title: const Text(
              'General Multi-Industry Guidance',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            selected: widget.selectedId == null,
            onTap: () => Navigator.of(context).pop(''),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, idx) {
                final c = filtered[idx];
                return ListTile(
                  title: Text(
                    c.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(c.category),
                  trailing: widget.selectedId == c.id
                      ? const Icon(Icons.check_circle, color: AppTheme.brandBlue)
                      : null,
                  onTap: () => Navigator.of(context).pop(c.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
