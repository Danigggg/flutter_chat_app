import 'package:flutter/material.dart';
import 'package:just_chatting_front_end/components/app_widgets.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/pages/chat_page.dart';

class RequestingChatPage extends StatefulWidget {
  final String recieverId;
  final String imageURL;
  final String reciverUsername;

  const RequestingChatPage({
    super.key,
    required this.recieverId,
    required this.imageURL,
    required this.reciverUsername,
  });

  @override
  State<RequestingChatPage> createState() => _RequestingChatPageState();
}

class _RequestingChatPageState extends State<RequestingChatPage> {
  Future<void> makeChatId() async {
    await makeDirectChat(widget.recieverId) ?? '';
    setState(() {
      
    });
  }

  Future<String> getChatId() async {
    String chatId = await retrieveChatId(widget.recieverId) ?? '';
    return chatId;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: getChatId(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white,));
        }
        if(snapshot.data!.isEmpty){
          return requestingPage();
        }


        if (snapshot.hasError || (snapshot.data ?? '').isEmpty) {
          return Scaffold(
            body: Center(child: Text('Errore nel creare la chat.')),
          );
        }

        final chatId = snapshot.data!;
        return DirectChatPage(
          chatId: chatId,
          recieverId: widget.recieverId,
          username: widget.reciverUsername,
          imagePath: widget.imageURL,
        );
      },
    );
  }

  Widget requestingPage() {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: BackButton(color: Colors.white),
        title: Row(
          children: [
            AppWidgets.profilePhoto(widget.imageURL, 18),
            const SizedBox(width: 12),
            Text(
              widget.reciverUsername,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'inter',
                fontSize: 25,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        color: Colors.black,
        width: double.infinity,
        height: double.infinity,
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => makeChatId(),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        "Inizia conversazione",
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'inter',
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}