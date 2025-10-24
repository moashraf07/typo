import 'package:dio/dio.dart';
import '../helpers/shared_preferences_helper.dart';
import '../di/dependency_injection.dart';
import '../api/api_constants.dart';
import '../../features/chat/services/chat_service.dart';
import '../../features/chat/cubit/chat_cubit.dart';
import '../../features/chat/data/repositories/chat_repository.dart';

class AuthService {
  static Future<void> updateAuthenticatedServices() async {
    final userData = await SharedPreferencesHelper.getUserData();
    final token = await SharedPreferencesHelper.getToken();
    
    if (userData == null || token == null) {
      throw Exception('User data or token not found');
    }

    // Get the existing Dio instance and update its headers
    final dio = getIt<Dio>();
    dio.options.headers['Authorization'] = 'Bearer $token';

    // Unregister existing instances if they exist
    if (getIt.isRegistered<ChatService>()) {
      getIt.unregister<ChatService>();
    }
    if (getIt.isRegistered<ChatCubit>()) {
      getIt.unregister<ChatCubit>();
    }

    // Create new repository and service
    final currentUserId = userData['id'] ?? 0;
    final chatRepository = ChatRepository(dio: dio, currentUserId: currentUserId);
    final chatService = ChatService(chatRepository);

    // Register new instances
    getIt.registerSingleton<ChatRepository>(chatRepository);
    getIt.registerSingleton<ChatService>(chatService);
    getIt.registerFactory(() => ChatCubit(getIt()));
  }
}
