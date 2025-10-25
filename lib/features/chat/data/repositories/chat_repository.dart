import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/api/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/helpers/shared_preferences_helper.dart';
import '../models/chat_user_model.dart';
import '../models/chat_message_model.dart';

class ChatRepository {
  final Dio dio;
  final int currentUserId;

  ChatRepository({
    required this.dio,
    required this.currentUserId,
  }) {
    dio.options.baseUrl = ApiConstants.baseUrl;
  }

  // Initialize headers with auth token
  Future<Map<String, dynamic>> _getAuthHeaders() async {
    final token = await SharedPreferencesHelper.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Either<Failure, List<ChatUser>>> getChatUsers() async {
    try {
      debugPrint('[ChatRepository] Getting chat users, currentUserId: $currentUserId');
      final headers = await _getAuthHeaders();
      final response = await dio.get(
        '/chat/users',  // Remove user ID from path as it might not be needed
        options: Options(headers: headers),
      );
      
      debugPrint('[ChatRepository] Response status: ${response.statusCode}');
      debugPrint('[ChatRepository] Response data: ${response.data}');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final List<dynamic> usersJson = response.data['data'] as List;
        debugPrint('[ChatRepository] Raw users data: $usersJson');
        final users = usersJson
            .map((json) => ChatUser.fromJson(json))
            .where((user) => user.id != currentUserId) // Exclude current user
            .toList();
        debugPrint('[ChatRepository] Processed ${users.length} users');
        return Right(users);
      }
      
      return Left(ServerFailure(
        message: response.data['message'] ?? 'Failed to fetch chat users',
      ));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await SharedPreferencesHelper.clearUserSession();
        return Left(ServerFailure(message: 'Session expired. Please login again.'));
      }
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to connect to server',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  Future<Either<Failure, List<ChatMessage>>> getChatMessages(int userId) async {
    try {
      debugPrint('[ChatRepository] Getting messages for userId: $userId');
      final headers = await _getAuthHeaders();
      final response = await dio.get(
        '/chat/messages/3',
        options: Options(headers: headers),
      );
      
      debugPrint('[ChatRepository] Get messages response:');
      debugPrint('  - Status Code: ${response.statusCode}');
      debugPrint('  - Response Data: ${response.data}');
      
      if (response.statusCode == 200) {
        final List<dynamic> messagesJson;
        
        if (response.data is Map && response.data.containsKey('messages')) {
          messagesJson = response.data['messages'] as List;
          debugPrint('  - Found messages in "messages" key');
        } else if (response.data is Map && response.data.containsKey('data')) {
          messagesJson = response.data['data'] as List;
          debugPrint('  - Found messages in "data" key');
        } else if (response.data is List) {
          messagesJson = response.data as List;
          debugPrint('  - Found messages in root array');
        } else {
          messagesJson = [];
          debugPrint('  - No messages found in response');
        }
        
        final messages = messagesJson
            .map((json) => ChatMessage.fromJson(json))
            .toList();
            
        debugPrint('[ChatRepository] Successfully loaded ${messages.length} messages');
        messages.forEach((msg) {
          debugPrint('  - Message: ${msg.message.length > 50 ? "${msg.message.substring(0,50)}..." : msg.message}');
          debugPrint('    From: ${msg.senderId} To: ${msg.receiverId} At: ${msg.createdAt}');
        });
        
        return Right(messages);
      }
      
      return Left(ServerFailure(
        message: response.data['message'] ?? 'Failed to fetch messages',
      ));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await SharedPreferencesHelper.clearUserSession();
        return Left(ServerFailure(message: 'Session expired. Please login again.'));
      }
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to connect to server',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  Future<Either<Failure, ChatMessage>> sendMessage(int userId, String message) async {
    try {
      debugPrint('[ChatRepository] Sending message:');
      debugPrint('  - To userId: $userId');
      debugPrint('  - From currentUserId: $currentUserId');
      debugPrint('  - Message: ${message.length > 200 ? "${message.substring(0,200)}..." : message}');
      
      final headers = await _getAuthHeaders();
      final response = await dio.put(
        '/chat/send/${userId.toString()}',
        data: {
          'message': message,
          'sender_id': currentUserId.toString(), // Convert to string as expected by API
          'receiver_id': userId.toString(), // Convert to string as expected by API
          'type': 'text' // Add message type as expected by API
        },
        options: Options(headers: headers),
      );
      
      debugPrint('\n[ChatRepository] Server Response:');
      debugPrint('  - Status Code: ${response.statusCode}');
      debugPrint('  - Response Status: ${response.data['status']}');
      debugPrint('  - Response Message: ${response.data['message']}');
      debugPrint('  - Response Data: ${response.data['data']}\n');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Try to get message from response data
        if (response.data['status'] == true && response.data['data'] != null) {
          debugPrint('[ChatRepository] Creating message from server response');
          final messageData = response.data['data'] as Map<String, dynamic>;
          
          final chatMessage = ChatMessage(
            senderId: int.parse(messageData['sender_id'].toString()),
            receiverId: int.parse(messageData['receiver_id'].toString()),
            message: messageData['message'],
            isRead: messageData['is_read'] == true || messageData['is_read'] == false,
            createdAt: messageData['created_at'],
            updatedAt: messageData['updated_at'],
          );
          
          debugPrint('[ChatRepository] Message created successfully:');
          debugPrint('  - Sender ID: ${chatMessage.senderId}');
          debugPrint('  - Receiver ID: ${chatMessage.receiverId}');
          debugPrint('  - Is Read: ${chatMessage.isRead}');
          debugPrint('  - Created At: ${chatMessage.createdAt}');
          
          return Right(chatMessage);
        }
        
        debugPrint('[ChatRepository] Warning: Server response missing data, creating local message');
        return Right(ChatMessage(
          senderId: currentUserId,
          receiverId: userId,
          message: message,
          isRead: false,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        ));
      }

      return Left(ServerFailure(
        message: response.data['message'] ?? 'Failed to send message',
      ));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await SharedPreferencesHelper.clearUserSession();
        return Left(ServerFailure(message: 'Session expired. Please login again.'));
      }
      debugPrint('[ChatRepository] DioException sendMessage: ${e.response?.statusCode} ${e.message}');
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to connect to server',
      ));
    } catch (e) {
      debugPrint('[ChatRepository] Unexpected error in sendMessage: $e');
      return Left(ServerFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  Future<Either<Failure, bool>> deleteConversation(int userId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await dio.delete(
        '/chat/delete',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return const Right(true);
      }
      
      return Left(ServerFailure(
        message: response.data['message'] ?? 'Failed to delete conversation',
      ));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await SharedPreferencesHelper.clearUserSession();
        return Left(ServerFailure(message: 'Session expired. Please login again.'));
      }
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to connect to server',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'An unexpected error occurred: $e'));
    }
  }
}
