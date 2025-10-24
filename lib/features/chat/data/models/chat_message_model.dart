class ChatMessage {
  final int senderId;
  final int receiverId;
  final String message;
  final bool isRead;
  final String createdAt;
  final String updatedAt;

  ChatMessage({
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      senderId: json['sender_id'] is String ? int.parse(json['sender_id']) : json['sender_id'],
      receiverId: json['receiver_id'] is String ? int.parse(json['receiver_id']) : json['receiver_id'],
      message: json['message'],
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'sender_id': senderId,
    'receiver_id': receiverId,
    'message': message,
    'is_read': isRead,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
