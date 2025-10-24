import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:equatable/equatable.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import '../data/models/chat_user_model.dart';
import '../data/models/chat_message_model.dart';
import '../services/chat_service.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatService _chatService;

  ChatCubit(this._chatService) : super(ChatInitial());

  Future<void> loadChatUsers() async {
    emit(ChatLoading());
    final result = await _chatService.getChatUsers();
    if (result.isNotEmpty) {
      emit(ChatUsersLoaded(result));
    } else {
      emit(const ChatError('No users available for chat'));
    }
  }

  Future<void> loadMessages(ChatUser user) async {
    final currentMessages = state is ChatMessagesLoaded 
        ? (state as ChatMessagesLoaded).messages
        : state is ChatLoading 
            ? (state as ChatLoading).currentMessages
            : null;

    emit(ChatLoading(currentMessages: currentMessages, currentUser: user));

    final result = await _chatService.getChatMessages(user.id);
    
    if (result.isEmpty && currentMessages != null) {
      // Keep current messages if no new ones and we have existing messages
      emit(ChatMessagesLoaded(currentMessages, user));
    } else {
      emit(ChatMessagesLoaded(result, user));
    }
  }

  Future<void> sendMessage(ChatUser user, String message) async {
    debugPrint('[ChatCubit] Sending message to userId=${user.id}');
    
    // Get current messages
    List<ChatMessage> currentMessages = [];
    if (state is ChatMessagesLoaded) {
      currentMessages = (state as ChatMessagesLoaded).messages;
    } else if (state is ChatLoading) {
      currentMessages = (state as ChatLoading).currentMessages ?? [];
    }
    
    // Optimistically add the message
    final now = DateTime.now().toIso8601String();
    final optimisticMessage = ChatMessage(
      senderId: user.id,
      receiverId: 1, // Admin ID
      message: message,
      isRead: false,
      createdAt: now,
      updatedAt: now,
    );
    
    emit(ChatMessagesLoaded([...currentMessages, optimisticMessage], user));
    
    // Send the message
    final sentMessage = await _chatService.sendMessage(1, message); // Always send to admin (ID: 1)
    debugPrint('[ChatCubit] Received message from service: $sentMessage');
    
    if (sentMessage != null) {
      debugPrint('[ChatCubit] Updating messages with server response');
      // Remove optimistic message and add the actual server response
      final updatedMessages = currentMessages.where((msg) => msg != optimisticMessage).toList()
        ..add(sentMessage);
      emit(ChatMessagesLoaded(updatedMessages, user));
    } else {
      debugPrint('[ChatCubit] Message send failed, reverting optimistic update');
      // Remove optimistic message on failure
      emit(ChatMessagesLoaded(currentMessages, user));
      emit(const ChatError('Failed to send message'));
    }
  }

  Future<void> deleteConversation(ChatUser user) async {
    final success = await _chatService.deleteConversation(user.id);
    if (success) {
      await loadChatUsers();
    } else {
      emit(const ChatError('Failed to delete conversation'));
    }
  }
}
