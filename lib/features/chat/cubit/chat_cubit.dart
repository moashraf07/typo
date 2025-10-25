import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:equatable/equatable.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import '../services/chat_storage_service.dart';
import '../data/models/chat_user_model.dart';
import '../data/models/chat_message_model.dart';
import '../services/chat_service.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatService _chatService;
  Timer? _pollTimer;
  ChatUser? _currentUser;

  ChatCubit(this._chatService) : super(ChatInitial()) {
    debugPrint('[ChatCubit] Initialized');
  }

  @override
  Future<void> close() {
    _stopPolling();
    return super.close();
  }

  Future<void> loadChatUsers() async {
    emit(ChatLoading());
    final result = await _chatService.getChatUsers();
    if (result.isNotEmpty) {
      emit(ChatUsersLoaded(result));
    } else {
      emit(const ChatError('No users available for chat'));
    }
  }

  void _startPolling(ChatUser user) {
    debugPrint('\n[ChatCubit] Starting polling mechanism:');
    debugPrint('  - For user ID: ${user.id}');
    debugPrint('  - User name: ${user.name}');
    debugPrint('  - Current state: ${state.runtimeType}');
    
    _stopPolling(); // Stop any existing polling
    _currentUser = user;
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      debugPrint('\n[ChatCubit] Poll timer triggered:');
      debugPrint('  - Timer ID: ${timer.tick}');
      debugPrint('  - Current user: ${_currentUser?.id}');
      debugPrint('  - Current state: ${state.runtimeType}');
      
      if (_currentUser != null) {
        _pollNewMessages(_currentUser!);
      } else {
        debugPrint('  ⚠️ Warning: Current user is null, skipping poll');
      }
    });
    debugPrint('  ✅ Polling started successfully\n');
  }

  void _stopPolling() {
    debugPrint('\n[ChatCubit] Stopping polling mechanism:');
    debugPrint('  - Timer active: ${_pollTimer?.isActive}');
    debugPrint('  - Current user: ${_currentUser?.id}');
    
    if (_pollTimer != null) {
      _pollTimer!.cancel();
      _pollTimer = null;
      debugPrint('  ✅ Timer cancelled successfully');
    } else {
      debugPrint('  ℹ️ No active timer to cancel');
    }
    
    _currentUser = null;
    debugPrint('  ✅ Polling stopped completely\n');
  }

  Future<void> _pollNewMessages(ChatUser user) async {
    debugPrint('\n[ChatCubit] Polling for new messages:');
    debugPrint('  - User ID: ${user.id}');
    debugPrint('  - Current state: ${state.runtimeType}');
    
    if (state is! ChatMessagesLoaded) {
      debugPrint('  ⚠️ Warning: Invalid state for polling (${state.runtimeType}), skipping');
      return;
    }

    final currentMessages = (state as ChatMessagesLoaded).messages;
    debugPrint('  - Current message count: ${currentMessages.length}');
    
    final latestMessageTime = currentMessages.isEmpty 
        ? null 
        : currentMessages.map((m) => m.createdAt).reduce((a, b) => a.compareTo(b) > 0 ? a : b);
    debugPrint('  - Latest message time: $latestMessageTime');
    
    debugPrint('  🔄 Fetching messages from server...');
    final result = await _chatService.getChatMessages(user.id);
    debugPrint('  - Server returned ${result.length} total messages');
    
    if (result.isEmpty) {
      debugPrint('  ℹ️ No messages returned from server');
      return;
    }

    // Filter for new messages only
    final newMessages = result.where((msg) {
      if (latestMessageTime == null) return true;
      return msg.createdAt.compareTo(latestMessageTime) > 0;
    }).toList();

    debugPrint('  - New messages found: ${newMessages.length}');
    
    if (newMessages.isNotEmpty) {
      debugPrint('  📝 Processing new messages:');
      newMessages.forEach((msg) {
        debugPrint('    • From: ${msg.senderId}, Content: ${msg.message.length > 30 ? "${msg.message.substring(0, 30)}..." : msg.message}');
      });
      
      final updatedMessages = [...currentMessages, ...newMessages];
      updatedMessages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      
      debugPrint('  💾 Saving to local storage...');
      await ChatStorageService.saveMessages(user.id, updatedMessages);
      
      debugPrint('  🔄 Updating UI with new messages');
      emit(ChatMessagesLoaded(updatedMessages, user));
      debugPrint('  ✅ Update complete\n');
    } else {
      debugPrint('  ℹ️ No new messages to process\n');
    }
  }

  Future<void> loadMessages(ChatUser user) async {
    debugPrint('\n[ChatCubit] Loading messages:');
    debugPrint('  - For user: ${user.id} (${user.name})');
    debugPrint('  - Current state: ${state.runtimeType}');
    
    final currentMessages = state is ChatMessagesLoaded 
        ? (state as ChatMessagesLoaded).messages
        : state is ChatLoading 
            ? (state as ChatLoading).currentMessages
            : null;
    
    debugPrint('  - Current messages in state: ${currentMessages?.length ?? 0}');
    emit(ChatLoading(currentMessages: currentMessages, currentUser: user));

    // Load messages from local storage first
    debugPrint('  📱 Loading messages from local storage...');
    final storedMessages = await ChatStorageService.getMessages(user.id);
    debugPrint('  - Found ${storedMessages.length} stored messages');
    
    if (storedMessages.isNotEmpty) {
      debugPrint('  🔄 Updating UI with stored messages');
      emit(ChatMessagesLoaded(storedMessages, user));
    }

    // Then fetch from server
    debugPrint('  🌐 Fetching messages from server...');
    final result = await _chatService.getChatMessages(user.id);
    debugPrint('  - Server returned ${result.length} messages');
    
    if (result.isNotEmpty) {
      debugPrint('  📝 Processing server messages:');
      // Merge with stored messages to avoid duplicates
      final allMessages = {...storedMessages, ...result}.toList();
      allMessages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      
      debugPrint('  - Total unique messages: ${allMessages.length}');
      debugPrint('  💾 Saving merged messages to local storage...');
      await ChatStorageService.saveMessages(user.id, allMessages);
      
      debugPrint('  🔄 Updating UI with all messages');
      emit(ChatMessagesLoaded(allMessages, user));
    } else if (storedMessages.isEmpty && currentMessages != null) {
      debugPrint('  ℹ️ No new messages, keeping current messages');
      emit(ChatMessagesLoaded(currentMessages, user));
    }

    debugPrint('  🔄 Starting message polling system');
    _startPolling(user);
    debugPrint('  ✅ Message loading complete\n');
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
      senderId: await SharedPreferencesHelper.getUserId(), // Get current user's ID
      receiverId: user.id, // Send to selected user
      message: message,
      isRead: false,
      createdAt: now,
      updatedAt: now,
    );
    
    // Add to local storage and state
    final updatedMessages = [...currentMessages, optimisticMessage];
    await ChatStorageService.saveMessages(user.id, updatedMessages);
    emit(ChatMessagesLoaded(updatedMessages, user));
    
    // Send the message
    final sentMessage = await _chatService.sendMessage(user.id, message); // Send to selected user
    debugPrint('[ChatCubit] Received message from service: $sentMessage');
    
    if (sentMessage != null) {
      debugPrint('[ChatCubit] Updating messages with server response');
      // Remove optimistic message and add the actual server response
      final finalMessages = currentMessages.where((msg) => msg != optimisticMessage).toList()
        ..add(sentMessage);
      await ChatStorageService.saveMessages(user.id, finalMessages);
      emit(ChatMessagesLoaded(finalMessages, user));
    } else {
      debugPrint('[ChatCubit] Message send failed, reverting optimistic update');
      // Remove optimistic message on failure
      await ChatStorageService.saveMessages(user.id, currentMessages);
      emit(ChatMessagesLoaded(currentMessages, user));
      emit(const ChatError('Failed to send message'));
    }
  }

  Future<void> deleteConversation(ChatUser user) async {
    final success = await _chatService.deleteConversation(user.id);
    if (success) {
      await ChatStorageService.deleteMessages(user.id);
      await loadChatUsers();
    } else {
      emit(const ChatError('Failed to delete conversation'));
    }
  }
}
