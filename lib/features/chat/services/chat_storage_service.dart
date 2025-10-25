import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/chat_message_model.dart';
import 'dart:async';

class ChatStorageService {
  static const int maxMessagesPerChat = 1000; // Limit for performance
  static const String _backupPrefix = 'chat_backup_';
  
  static const String _messagePrefix = 'chat_messages_';

  static String _getKey(int userId) => '$_messagePrefix$userId';

  static Future<void> saveMessages(int userId, List<ChatMessage> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getKey(userId);
      final backupKey = '$_backupPrefix$userId';
      
      // Keep only the most recent messages if we exceed the limit
      if (messages.length > maxMessagesPerChat) {
        messages = messages.skip(messages.length - maxMessagesPerChat).toList();
      }
      
      final messagesJson = messages.map((m) => m.toJson()).toList();
      final encodedMessages = jsonEncode(messagesJson);
      
      // Save to both primary and backup storage
      await Future.wait([
        prefs.setString(key, encodedMessages),
        prefs.setString(backupKey, encodedMessages),
      ]);
    } catch (e) {
      print('Error saving messages: $e');
      // Try to save to backup only if primary fails
      try {
        final prefs = await SharedPreferences.getInstance();
        final backupKey = '$_backupPrefix$userId';
        final messagesJson = messages.map((m) => m.toJson()).toList();
        await prefs.setString(backupKey, jsonEncode(messagesJson));
      } catch (e) {
        print('Error saving backup messages: $e');
      }
    }
  }

  static Future<List<ChatMessage>> getMessages(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getKey(userId);
    final backupKey = '$_backupPrefix$userId';
    
    try {
      // Try to get messages from primary storage
      final messagesString = prefs.getString(key);
      if (messagesString != null) {
        final List<dynamic> jsonList = jsonDecode(messagesString);
        return jsonList.map((json) => ChatMessage.fromJson(json)).toList();
      }
      
      // If primary fails, try backup
      final backupString = prefs.getString(backupKey);
      if (backupString != null) {
        final List<dynamic> jsonList = jsonDecode(backupString);
        final messages = jsonList.map((json) => ChatMessage.fromJson(json)).toList();
        // Restore primary from backup
        await saveMessages(userId, messages);
        return messages;
      }
      
      return [];
    } catch (e) {
      print('Error loading messages from storage: $e');
      try {
        // Try backup if primary decode fails
        final backupString = prefs.getString(backupKey);
        if (backupString != null) {
          final List<dynamic> jsonList = jsonDecode(backupString);
          return jsonList.map((json) => ChatMessage.fromJson(json)).toList();
        }
      } catch (e) {
        print('Error loading backup messages: $e');
      }
      return [];
    }
  }

  static Future<void> deleteMessages(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getKey(userId);
    await prefs.remove(key);
  }

  static Future<void> addMessage(int userId, ChatMessage message) async {
    final messages = await getMessages(userId);
    messages.add(message);
    await saveMessages(userId, messages);
  }
}