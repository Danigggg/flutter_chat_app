import 'package:flutter/material.dart';
import 'package:just_chatting_front_end/components/map_to_color.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/pages/auth_gate.dart';


class ChatWidget extends StatelessWidget {
  final Map<String, dynamic> message;

  const ChatWidget({
    super.key,
    required this.message
  });

  @override
  Widget build(BuildContext context) {
    final bool sentBySystem = message['sent_by_system'] ;   
    final bool isMe = sentBySystem == false? message['sender_id'] == AuthGate.id: false;
    final bool hasImage = message['image'] != null;
    final bool hasText =
        message['text'] != null && message['text'].toString().isNotEmpty;
    
    return Container(
      margin: EdgeInsetsGeometry.symmetric(vertical: 4),
      child: Align(
        alignment: sentBySystem == false? isMe ? Alignment.centerRight : Alignment.centerLeft : Alignment.center,
        child: hasImage
            ? bubbleWithImage(hasText, isMe, context)
            : bubbleWithTextOnly(isMe,sentBySystem, context),
      ),
    );
  }

  Widget bubbleWithImage(
      bool hasText, bool isMe, BuildContext context) {
      Widget imgWidget = Image.network(
          message['image'],
          width: double.infinity,
          fit: BoxFit.cover,
        );
      if (!hasText) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.8,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => Dialog(
                        backgroundColor: Colors.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 10),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.8,
                                maxHeight: MediaQuery.of(context).size.height * 0.9,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Image.network(
                                    message['image'],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: imgWidget,
                ),

                Positioned(
                  bottom: 6,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(100),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      formatChatTime(DateTime.parse(message['time']).toLocal()),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontFamily: 'inter',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.8,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isMe ? Colors.blue : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if(message['username'] != null && !isMe)
              Text(
                message['username'],
                style: TextStyle(
                  color:  MapToColor().get(message['sender_id']),
                  fontSize: 13,
                  fontFamily: 'inter',
                ),
              ),
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.9,
                            maxHeight: MediaQuery.of(context).size.height * 0.7,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.network(
                                message['image'],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          message['text'],
                          style: TextStyle(
                          color: isMe ? Colors.white : Colors.black,
                          fontSize: 15,
                          fontFamily: 'inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: imgWidget,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10,10,10,0),
              child: Text(
                message['text'],
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black,
                  fontSize: 15,
                  fontFamily: 'inter',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0,0,10,5),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatChatTime(DateTime.parse(message['time']).toLocal()),
                  style: TextStyle(
                    color: isMe ? Colors.white70 : Colors.black54,fontFamily: 'inter', fontSize: 10
                    ),
                  ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget bubbleWithTextOnly(bool isMe,bool sentBySystem, BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.8,
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: sentBySystem == true? Colors.grey.shade500 : isMe ? Colors.blue : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if(message['username'] != null && !isMe)
                Text(
                  message['username'],
                  style: TextStyle(
                    color: MapToColor().get(message['sender_id']),
                    fontSize: 13,
                    fontFamily: 'inter',
                  ),
                ),

              Text(
                message['text'],
                style: TextStyle(
                  color: sentBySystem == true? Colors.black : isMe ? Colors.white : Colors.black,
                  fontSize: 15,
                  fontFamily: 'inter',
                ),
              ),
          
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatChatTime(DateTime.parse(message['time']).toLocal()),
                  style: TextStyle(
                    color: isMe ? Colors.white70 : Colors.black54,fontFamily: 'inter', fontSize: 10
                    ),
                  ),
              )
            ],
          ),
        ),
      ),
    );
  }
}