part of 'chat_cubit.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {
  final List<ChatMessage>? currentMessages;
  final ChatUser? currentUser;

  const ChatLoading({this.currentMessages, this.currentUser});

  @override
  List<Object?> get props => [currentMessages, currentUser];
}

class ChatUsersLoaded extends ChatState {
  final List<ChatUser> users;

  const ChatUsersLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

class ChatMessagesLoaded extends ChatState {
  final List<ChatMessage> messages;
  final ChatUser user;

  const ChatMessagesLoaded(this.messages, this.user);

  @override
  List<Object?> get props => [messages, user];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
