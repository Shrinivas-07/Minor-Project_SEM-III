import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Clean block-based AI message renderer stripping raw '###', '**', '---'
/// syntax and formatting Topics, Sub-Topics, Lists, Tables, and Inline Code.
class FormattedAiMessage extends StatelessWidget {
  const FormattedAiMessage({
    super.key,
    required this.content,
    this.isDark = false,
  });

  final String content;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (content.trim().isEmpty) return const SizedBox.shrink();
    final blocks = _parseBlocks(content);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          _buildBlock(blocks[i]),
          if (i < blocks.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildBlock(_MsgBlock block) {
    final textColor = isDark ? Colors.white : AppTheme.inkPrimary;
    final bodyColor = isDark ? Colors.white.withValues(alpha: 0.92) : AppTheme.inkSecondary;

    switch (block.type) {
      case _BlockType.divider:
        return Divider(
          color: isDark ? Colors.white24 : AppTheme.borderSubtle,
          height: 12,
        );
      case _BlockType.topicHeading:
        return Container(
          padding: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.white24 : AppTheme.borderSubtle,
              ),
            ),
          ),
          child: Text(
            block.text,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        );
      case _BlockType.subtopicHeading:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 3.5,
              height: 15,
              decoration: BoxDecoration(
                color: AppTheme.brandBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                block.text,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ],
        );
      case _BlockType.orderedList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: block.items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white12 : AppTheme.brandBlueSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.prefix,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppTheme.brandBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: _renderInline(item.text, bodyColor, textColor)),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      case _BlockType.bulletList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: block.items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.5, left: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 6.5, right: 9),
                        decoration: const BoxDecoration(
                          color: AppTheme.brandBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(child: _renderInline(item.text, bodyColor, textColor)),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      case _BlockType.table:
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? Colors.white24 : AppTheme.borderSubtle,
              ),
            ),
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: TableBorder.symmetric(
                inside: BorderSide(
                  color: isDark ? Colors.white12 : AppTheme.borderSubtle,
                ),
              ),
              children: [
                if (block.headers.isNotEmpty)
                  TableRow(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : AppTheme.bgMuted,
                    ),
                    children: block.headers
                        .map(
                          (h) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Text(
                              h.replaceAll('**', ''),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                for (final row in block.rows)
                  TableRow(
                    children: row
                        .map(
                          (cell) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6.5,
                            ),
                            child: _renderInline(cell, bodyColor, textColor),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
        );
      case _BlockType.paragraph:
        return _renderInline(block.text, bodyColor, textColor);
    }
  }

  Widget _renderInline(String raw, Color baseColor, Color strongColor) {
    final spans = <InlineSpan>[];
    final tokenRegex = RegExp(r'(`[^`]+`|\*\*[^*]+\*\*|\*[^*]+\*)');
    var cursor = 0;

    for (final match in tokenRegex.allMatches(raw)) {
      if (match.start > cursor) {
        final plain = raw
            .substring(cursor, match.start)
            .replaceAll('**', '')
            .replaceAll('`', '');
        spans.add(TextSpan(text: plain));
      }

      final token = match.group(0)!;
      if (token.startsWith('`') && token.endsWith('`') && token.length > 2) {
        spans.add(
          TextSpan(
            text: ' ${token.substring(1, token.length - 1)} ',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: strongColor,
              backgroundColor: isDark ? Colors.white12 : AppTheme.bgMuted,
            ),
          ),
        );
      } else {
        final inner = token.replaceAll(RegExp(r'^\*+|\*+$'), '');
        spans.add(
          TextSpan(
            text: inner,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: strongColor,
            ),
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < raw.length) {
      final tail = raw
          .substring(cursor)
          .replaceAll('**', '')
          .replaceAll('`', '');
      spans.add(TextSpan(text: tail));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 13.5,
          height: 1.48,
          color: baseColor,
        ),
        children: spans,
      ),
    );
  }

  static final RegExp _ruleRegex = RegExp(r'^[-*_]{3,}$');
  static final RegExp _headingRegex = RegExp(r'^(#{1,6})\s+(.*)$');
  static final RegExp _labelHeadingRegex =
      RegExp(r'^(Topic|Sub-Topic|Phase\s+\d+|Step\s+\d+):\s*(.*)$', caseSensitive: false);
  static final RegExp _numberRegex = RegExp(r'^(\d+)[.)]\s+(.*)$');
  static final RegExp _bulletRegex = RegExp(r'^[-*•+]\s+(.*)$');
  static final RegExp _sepCellRegex = RegExp(r'^:?-+:?$');

  List<_MsgBlock> _parseBlocks(String src) {
    final blocks = <_MsgBlock>[];
    final lines = src.split('\n');
    List<_ListEntry>? currentList;
    _BlockType? currentListType;
    List<String>? tableHeaders;
    List<List<String>>? tableRows;

    void flushList() {
      if (currentList != null && currentList!.isNotEmpty && currentListType != null) {
        blocks.add(_MsgBlock(type: currentListType!, items: currentList!));
      }
      currentList = null;
      currentListType = null;
    }

    void flushTable() {
      if (tableHeaders != null && tableRows != null && tableRows!.isNotEmpty) {
        blocks.add(
          _MsgBlock(
            type: _BlockType.table,
            headers: tableHeaders!,
            rows: tableRows!,
          ),
        );
      }
      tableHeaders = null;
      tableRows = null;
    }

    for (final rawLine in lines) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty) {
        flushList();
        flushTable();
        continue;
      }

      if (_ruleRegex.hasMatch(trimmed)) {
        flushList();
        flushTable();
        blocks.add(const _MsgBlock(type: _BlockType.divider));
        continue;
      }

      if (trimmed.startsWith('|') && trimmed.endsWith('|')) {
        flushList();
        final cells = trimmed
            .substring(1, trimmed.length - 1)
            .split('|')
            .map((c) => c.trim())
            .toList();
        if (cells.every((c) => _sepCellRegex.hasMatch(c))) continue;
        if (tableHeaders == null) {
          tableHeaders = cells;
          tableRows = [];
        } else {
          tableRows!.add(cells);
        }
        continue;
      } else {
        flushTable();
      }

      final headingMatch = _headingRegex.firstMatch(trimmed);
      if (headingMatch != null) {
        flushList();
        final level = headingMatch.group(1)!.length;
        final text = headingMatch.group(2)!.replaceAll('**', '').trim();
        blocks.add(
          _MsgBlock(
            type: level <= 2 ? _BlockType.topicHeading : _BlockType.subtopicHeading,
            text: text,
          ),
        );
        continue;
      }

      final labelMatch = _labelHeadingRegex.firstMatch(trimmed);
      if (labelMatch != null) {
        flushList();
        final prefix = labelMatch.group(1)!;
        final body = labelMatch.group(2)!.replaceAll('**', '').trim();
        final isTopic = prefix.toLowerCase() == 'topic';
        blocks.add(
          _MsgBlock(
            type: isTopic ? _BlockType.topicHeading : _BlockType.subtopicHeading,
            text: body.isNotEmpty ? '$prefix: $body' : prefix,
          ),
        );
        continue;
      }

      final numberMatch = _numberRegex.firstMatch(trimmed);
      if (numberMatch != null) {
        if (currentListType != _BlockType.orderedList) {
          flushList();
          currentListType = _BlockType.orderedList;
          currentList = [];
        }
        currentList!.add(
          _ListEntry(prefix: numberMatch.group(1)!, text: numberMatch.group(2)!),
        );
        continue;
      }

      final bulletMatch = _bulletRegex.firstMatch(trimmed);
      if (bulletMatch != null) {
        if (currentListType != _BlockType.bulletList) {
          flushList();
          currentListType = _BlockType.bulletList;
          currentList = [];
        }
        currentList!.add(_ListEntry(prefix: '•', text: bulletMatch.group(1)!));
        continue;
      }

      flushList();
      blocks.add(_MsgBlock(type: _BlockType.paragraph, text: trimmed));
    }

    flushList();
    flushTable();
    return blocks;
  }
}

enum _BlockType {
  divider,
  topicHeading,
  subtopicHeading,
  orderedList,
  bulletList,
  table,
  paragraph,
}

class _ListEntry {
  const _ListEntry({required this.prefix, required this.text});
  final String prefix;
  final String text;
}

class _MsgBlock {
  const _MsgBlock({
    required this.type,
    this.text = '',
    this.items = const [],
    this.headers = const [],
    this.rows = const [],
  });

  final _BlockType type;
  final String text;
  final List<_ListEntry> items;
  final List<String> headers;
  final List<List<String>> rows;
}
