// ignore_for_file: avoid_print
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:just_chatting_front_end/components/app_widgets.dart';
import 'package:just_chatting_front_end/components/chat_text.dart';
import 'package:just_chatting_front_end/components/message_text_field.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/main.dart';
import 'package:just_chatting_front_end/pages/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DirectChatPage extends StatefulWidget{
  const DirectChatPage({super.key, required this.chatId, required this.recieverId, required this.username, required this.imagePath});
  final String chatId;
  final String recieverId;
  final String username;
  final String imagePath;
  @override
  State<StatefulWidget> createState() => _DirectChatPage();
}
class _DirectChatPage extends State<DirectChatPage> {
  late TextEditingController controller = TextEditingController();
  RealtimeChannel channel = supabase.channel('public:messages1');
  ScrollController scrollController = ScrollController();
  FocusNode textFocusNode = FocusNode();
  ValueNotifier<List<dynamic>> messages = ValueNotifier([]);
  late Future<void> _messagesFuture;
  @override
  void dispose() {
    textFocusNode.dispose();
    scrollController.dispose();
    
    super.dispose();
  }

  @override
  void initState(){
    channel
    .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'messages',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'chat_id', value: widget.chatId),
        callback: (payload) {
          messages.value = [...messages.value,payload.newRecord];
        })
    .subscribe();
    _messagesFuture = getMessages(); 
    super.initState();
  }

  Future<void> sendM(String content) async {
    sendMessage(content,widget.chatId,AuthGate.username!, controller, "DIRECT", AuthGate.imagePath ?? '');
  }

  Future<void> getMessages() async {
    final data = await getMessagesChat(widget.chatId,"DIRECT");

    messages.value = data;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _messagesFuture,
      builder: (context, asyncSnapshot) {
        if(asyncSnapshot.connectionState == ConnectionState.waiting){
          return const Scaffold(backgroundColor:Colors.black, body: Center(child: CircularProgressIndicator(color: Colors.white,),),);
        }
        if(asyncSnapshot.hasError){
          return const Scaffold(backgroundColor:Colors.black, body: Center(child: CircularProgressIndicator(color: Colors.white,),),);
        }
        return SafeArea(
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              leading: BackButton(color: Colors.white,),
              title: Row(
                children: [
                  AppWidgets.profilePhoto(widget.imagePath, 18),
                  SizedBox(width: 12,),
                  Text(widget.username, style: TextStyle(color: Colors.white, fontFamily: 'inter', fontSize: 25),),
                ],
              ),
            ),
            body: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              color: Colors.black,
              width: double.infinity,
              height: double.infinity,
              child: Column(
                children: [
                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: messages,
                      builder: (context, value, child) {
                        return GroupedListView<dynamic, DateTime>(
                          elements: messages.value,
                          controller: scrollController,
                          groupBy: (message) {
                            DateTime dt = DateTime.parse(message['time']).toLocal();
                            return DateTime(dt.year, dt.month, dt.day);
                          },
                          order: GroupedListOrder.DESC,
                          reverse: true,
                          itemComparator:  (a, b) => DateTime.parse(a['time'])
                              .compareTo(DateTime.parse(b['time'])),
                          groupSeparatorBuilder: (DateTime date) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    formatDateHeader(date),
                                    style: const TextStyle(fontSize: 13),
                        
                                  ),
                                ),
                              ),
                            );
                          },

                          itemBuilder: (context, dynamic message) => ChatWidget(message: message,)                          
                        );
                      }
                    ),
                  ),
          
                  MessageTextField(
                    controller: controller,
                    focusNode: textFocusNode,
                    iconPrefix: CupertinoIcons.pen,
                    hintText: 'Scrivi un messaggio',
                    onSubmitted: (value) => sendM(controller.text),
                    chatId: widget.chatId,
                    type: "DIRECT",
                    thickness: 4
                  )
                ],
              )
            ),
          ),
        );
      }
    );
  }
}

class GroupChatPage extends StatefulWidget{
  const GroupChatPage({super.key, required this.chatId, required this.groupName, required this.referencingPhoto});
  final String chatId;
  final String groupName;
  final String referencingPhoto;
  @override
  State<StatefulWidget> createState() => _GroupChatPage();
}

class _GroupChatPage extends State<GroupChatPage>{

  late TextEditingController controller = TextEditingController();
  RealtimeChannel channel = supabase.channel('public:messages1');
  ScrollController scrollController = ScrollController();
  FocusNode textFocusNode = FocusNode();
  ValueNotifier<List<dynamic>> messages = ValueNotifier([]);
  late Future<void> messagesFuture;
  List<String> people = [];

  @override
  void dispose() {
    textFocusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  void initState(){
    channel.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'chat_id', value: widget.chatId),
      callback: (payload) async {
        final username = await getUsername(payload.newRecord['sender_id']);

        payload.newRecord['username'] = username;

        print(username);

        messages.value = [...messages.value, payload.newRecord];
      })
    .subscribe();
    messagesFuture = getMessages();
    super.initState();
  }

  Future<void> sendM(String content) async {
    sendMessage(content,widget.chatId, widget.groupName, controller, "GROUP", widget.referencingPhoto);
  }

  Future<void> getMessages() async {
    messages.value = await getMessagesChat(widget.chatId, "GROUP");
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: messagesFuture,
      builder: (context, asyncSnapshot) {
        return SafeArea(
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              leading: BackButton(color: Colors.white,),
              title: Row(
                children: [
                  AppWidgets.profilePhoto(widget.referencingPhoto, 18),
                  SizedBox(width: 12,),
                  Text(widget.groupName, style: TextStyle(color: Colors.white, fontFamily: 'inter', fontSize: 25),),
                ],
              ),
            ),
          body: Container(
            padding: EdgeInsets.symmetric(horizontal: 10),
            color: Colors.black,
            width: double.infinity,
            height: double.infinity,
            child: Column(
              children: [
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: messages,
                    builder: (context, value, child) {
                      return GroupedListView<dynamic, DateTime>(
                        elements: messages.value,
                        controller: scrollController,
                        groupBy: (message) {
                          DateTime dt = DateTime.parse(message['time']).toLocal();
                          return DateTime(dt.year, dt.month, dt.day);
                        },
                        order: GroupedListOrder.DESC,
                        reverse: true,
                        groupSeparatorBuilder: (DateTime date) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  formatDateHeader(date),
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ),
                          );
                        },
        
                        itemBuilder: (context, dynamic message) => ChatWidget(message: message)
                      );
                    }
                  ),
                ),
                MessageTextField(
                    controller: controller,
                    focusNode: textFocusNode,
                    iconPrefix: CupertinoIcons.pen,
                    hintText: 'Scrivi un messaggio',
                    onSubmitted: (value) => sendM(controller.text),
                    chatId: widget.chatId,
                    type: "GROUP",
                    thickness: 4,
                  )
              ],
            )
          ),
        ),
        );
      }
    );
  }
}

class DirectChatLook extends StatelessWidget {
  final String username;
  final String chatId;
  final String userId;
  final String? lastMessage;
  final DateTime? timeLastMessage;
  final String imagePath;
  final String? lastImageofLastMessage;
  final ValueNotifier<List<Map<String, String>>> notifier;

  const DirectChatLook({
    super.key,
    required this.username,
    required this.chatId,
    required this.userId,
    required this.lastMessage,
    required this.timeLastMessage,
    required this.imagePath,
    required this.notifier,
    required this.lastImageofLastMessage
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => 
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => DirectChatPage(chatId: chatId, recieverId: userId, username:username, imagePath: imagePath),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              final tween = Tween(begin: begin, end: end)
                .chain(CurveTween(curve: Curves.easeInOut));
            
                final offsetAnimation = animation.drive(tween);
            
                return SlideTransition(
                  position: offsetAnimation,
                  child: child,
                );
              }
            )
          )
      ,
    child: Container(
      padding: const EdgeInsets.all(10),
      color: Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppWidgets.profilePhoto(imagePath, 22),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: 
                        Row(
                          children:[ 
                            Text(
                            username,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'inter',
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis
                            ),
                            SizedBox(width: 7,),
                            AppWidgets.onlineDot(notifier, userId, 8),
                          ],
                        ),
                    ),
                    Text(
                      timeLastMessage != null
                          ? formatChatTime(timeLastMessage!)
                          : '',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                lastImageofLastMessage != null
                  ? Row(
                      children: [
                        const Text(
                          "📷  ",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          lastMessage!,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    )
                  : Text(
                      lastMessage!,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                
              ],
            ),
          ),
        ],
      ),
    )
  );
  }
}

class GroupChatLook extends StatelessWidget {
  final String name;
  final String referencingPhoto;
  final String chatId;
  final String? lastMessage;
  final DateTime? timeLastMessage;
  final String? lastImageofLastMessage;
  final ValueNotifier<List<Map<String, String>>> notifier;

  const GroupChatLook({
    super.key,
    required this.name,
    required this.chatId,
    required this.lastMessage,
    required this.notifier, 
    required this.referencingPhoto,
    required this.timeLastMessage, required this.lastImageofLastMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      color: Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppWidgets.profilePhoto(referencingPhoto, 22),
          const SizedBox(width: 12),
    
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'inter',
                                fontSize: 15,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ),
                    Text(
                      timeLastMessage != null
                          ? formatChatTime(timeLastMessage!)
                          : '',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
    
                const SizedBox(height: 4),
    
                Text(
                  lastMessage ?? 'Nessun messaggio',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
