import 'package:flutter/material.dart';
import '../../../core/error/failures.dart';
import '../data/models/chat_user_model.dart';
import '../data/models/chat_message_model.dart';
import '../data/repositories/chat_repository.dart';

class ChatService {
  final ChatRepository _repository;
  
  ChatService(ChatRepository repository)
      : assert(repository != null, 'ChatRepository cannot be null'),
        _repository = repository {
    debugPrint('[ChatService] Initialized with repository');
  }

  Future<List<ChatUser>> getChatUsers() async {
    assert(_repository != null, 'ChatRepository is null');
    debugPrint('[ChatService] Getting chat users...');
    final result = await _repository.getChatUsers();
    return result.fold(
      (failure) {
        debugPrint('[ChatService] Error getting chat users: ${failure.message}');
        return [];
      },
      (users) {
        debugPrint('[ChatService] Successfully got ${users.length} chat users');
        return users;
      },
    );
  }

  Future<ChatUser?> getDashboardUser() async {
    try {
      // Always return server account with ID 1
      final now = DateTime.now();
      return ChatUser(
        id: 1,
        name: 'Server Admin',
        role: 'admin',
        email: 'admin@server.com',
        createdAt: now,
        updatedAt: now,
        isVerified: true,
      );
    } catch (e) {
      debugPrint('[ChatService] Error getting dashboard user: $e');
      return null;
    }
  }

  Future<List<ChatMessage>> getChatMessages(int userId) async {
    final result = await _repository.getChatMessages(userId);
    return result.fold(
      (failure) {
        debugPrint('[ChatService] Error getting messages: ${failure.message}');
        return [];
      },
      (messages) {
        // Sort messages by date
        messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return messages;
      },
    );
  }

  Future<ChatMessage?> sendMessage(int receiverId, String message) async {
    final result = await _repository.sendMessage(receiverId, message);
    return result.fold(
      (failure) {
        debugPrint('[ChatService] Error sending message: ${failure.message}');
        return null;
      },
      (chatMessage) => chatMessage,
    );
  }

  Future<bool> deleteConversation(int userId) async {
    final result = await _repository.deleteConversation(userId);
    return result.fold(
      (failure) {
        debugPrint('[ChatService] Error deleting conversation: ${failure.message}');
        return false;
      },
      (success) => success,
    );
  }
}
