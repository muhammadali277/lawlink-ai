import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';

void main() {
  final summary = ConversationSummary.fromMap({
    'id': 'conv1',
    'client_id': 'client',
    'lawyer_id': 'lawyer',
    'last_message': 'Hello',
    'last_sender_id': 'client',
    'last_message_time': '2026-12-09T10:00:00+00:00',
    'client': {'name': 'Sara', 'profile_image': null},
    'lawyer': {'name': 'Adv. Khan', 'profile_image': 'https://img/l.png'},
    'unread_count': 3,
    'is_seen': false,
  });

  test('conversation_summaries row is parsed, including nested party data', () {
    expect(summary.unreadCount, 3);
    expect(summary.isSeen, isFalse);
    expect(summary.lastMessage, 'Hello');
  });

  test('"other party" helpers depend on who is looking', () {
    expect(summary.otherPartyName('client'), 'Adv. Khan');
    expect(summary.otherPartyImage('client'), 'https://img/l.png');
    expect(summary.otherPartyId('client'), 'lawyer');

    expect(summary.otherPartyName('lawyer'), 'Sara');
    expect(summary.otherPartyImage('lawyer'), isNull);
    expect(summary.otherPartyId('lawyer'), 'client');

    expect(summary.lastMessageIsMine('client'), isTrue);
    expect(summary.lastMessageIsMine('lawyer'), isFalse);
  });

  test('empty conversations get a friendly preview', () {
    final empty = ConversationSummary.fromMap({
      'id': 'c',
      'client_id': 'a',
      'lawyer_id': 'b',
      'last_message': '',
      'last_message_time': '2026-12-09T10:00:00Z',
    });
    expect(empty.lastMessage, 'No messages yet');
    expect(empty.unreadCount, 0);
    expect(empty.clientName, 'Client');
  });

  test('ChatMessage.fromMap', () {
    final m = ChatMessage.fromMap({
      'id': 'm1',
      'conversation_id': 'conv1',
      'sender_id': 'a',
      'receiver_id': 'b',
      'content': 'Hi',
      'is_seen': true,
      'created_at': '2026-12-09T10:00:00Z',
    });
    expect(m.content, 'Hi');
    expect(m.isSeen, isTrue);
    expect(m.createdAt.toUtc(), DateTime.utc(2026, 12, 9, 10));
  });

  group('ChatMessage.validateDraft', () {
    test('normal and blank drafts are not errors', () {
      expect(ChatMessage.validateDraft('Assalam o Alaikum'), isNull);
      expect(ChatMessage.validateDraft('   '), isNull);
    });

    test('overlong drafts are refused', () {
      expect(
        ChatMessage.validateDraft('x' * (ChatMessage.maxLength + 1)),
        isNotNull,
      );
    });
  });
}
