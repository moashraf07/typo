// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:real_state/features/chat/cubit/chat_cubit.dart';
// import 'package:real_state/features/chat/data/models/chat_message_model.dart';

// class ChatScreen extends StatefulWidget {
//   const ChatScreen({Key? key}) : super(key: key);

//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen> {
//   final TextEditingController _messageController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     // Initialize chat when screen opens
//     context.read<ChatCubit>().initializeChat();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: BlocBuilder<ChatCubit, ChatState>(
//           builder: (context, state) {
//             if (state is ChatMessagesLoaded) {
//               return Text(state.dashboardUser.name);
//             }
//             return const Text('Dashboard Chat');
//           },
//         ),
//       ),
//       body: BlocBuilder<ChatCubit, ChatState>(
//         builder: (context, state) {
//           if (state is ChatLoading) {
//             return const Center(child: CircularProgressIndicator());
//           }
          
//           if (state is ChatError) {
//             return Center(child: Text(state.message));
//           }
          
//           if (state is ChatMessagesLoaded) {
//             return Column(
//               children: [
//                 Expanded(
//                   child: ListView.builder(
//                     reverse: true,
//                     itemCount: state.messages.length,
//                     itemBuilder: (context, index) {
//                       final message = state.messages[index];
//                       return _buildMessageBubble(message);
//                     },
//                   ),
//                 ),
//                 _buildMessageInput(),
//               ],
//             );
//           }
          
//           return const Center(child: Text('Start a conversation'));
//         },
//       ),
//     );
//   }

//   Widget _buildMessageBubble(ChatMessage message) {
//     final isSentByMe = message.isFromMe;
    
//     return Align(
//       alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: isSentByMe ? Colors.blue : Colors.grey[300],
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Text(
//           message.message,
//           style: TextStyle(
//             color: isSentByMe ? Colors.white : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildMessageInput() {
//     return Container(
//       padding: const EdgeInsets.all(8),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _messageController,
//               decoration: const InputDecoration(
//                 hintText: 'Type a message...',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           IconButton(
//             icon: const Icon(Icons.send),
//             onPressed: () {
//               final message = _messageController.text.trim();
//               if (message.isNotEmpty) {
//                 context.read<ChatCubit>().sendMessage(message);
//                 _messageController.clear();
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _messageController.dispose();
//     super.dispose();
//   }
// }
