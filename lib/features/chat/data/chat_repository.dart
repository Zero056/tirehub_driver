import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

class ChatMessage {
  ChatMessage(this.raw);
  final Map<String, dynamic> raw;
  String get id => raw['name'] ?? '';
  String get body => raw['body'] ?? '';
  String get role => raw['sender_role'] ?? '';
  String get sender => raw['sender_name'] ?? '';
  bool get mine => raw['is_mine'] == true;
  String get created => raw['created'] ?? '';
}

/// Chat & support API (shared by both apps; the server decides which side the caller is on).
class ChatRepository {
  ChatRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> messages(String conversation, {String? after}) =>
      _api.get('chat.messages', query: {'conversation': conversation, 'after': after});

  Future<void> send(String conversation, String body) =>
      _api.post('chat.send', body: {'conversation': conversation, 'body': body});

  Future<String> openOrderChat(String order) async =>
      (await _api.post<Map<String, dynamic>>('chat.open_order_chat', body: {'order': order}))['conversation'] as String;

  Future<String> openTaskChat(String assignment) async =>
      (await _api.post<Map<String, dynamic>>('chat.open_task_chat', body: {'assignment': assignment}))['conversation']
          as String;

  Future<List<Map<String, dynamic>>> conversations({String scope = 'all'}) async {
    final data = await _api.get<Map<String, dynamic>>('chat.conversations', query: {'scope': scope});
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  Future<List<Map<String, dynamic>>> myTickets() async {
    final data = await _api.get<Map<String, dynamic>>('chat.my_tickets');
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  Future<Map<String, dynamic>> createTicket(String subject, String description, {String? order}) =>
      _api.post('chat.create_ticket', body: {'subject': subject, 'description': description, 'order': order});
}

final chatRepositoryProvider = Provider((ref) => ChatRepository(ref.read(apiClientProvider)));
