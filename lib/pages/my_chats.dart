import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_chatting_front_end/components/my_textfield.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/main.dart';
import 'package:just_chatting_front_end/pages/auth_gate.dart';
import 'package:just_chatting_front_end/pages/chat_page.dart';
import 'package:just_chatting_front_end/pages/persons_pick.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class MyChats extends StatefulWidget{
  const MyChats({super.key, required this.notifier});
  final ValueNotifier<List<Map<String,String>>> notifier;
  @override
  State<MyChats> createState() => _MyChatsState();
}

class _MyChatsState extends State<MyChats> {
  ValueNotifier<List<dynamic>> myChatsNotifier = ValueNotifier([]);
  TextEditingController groupnameController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  late Future<void> initChats;
  late PersonsPick persons;

  @override
  void initState() {
    initChats = getChats();
    persons = PersonsPick(notifier: widget.notifier, id: AuthGate.id!);
    supabase
    .channel('public:messages')
    .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      callback: (payload) {
        final newMsg = payload.newRecord;
        final chatId = newMsg['chat_id'];
        final text = newMsg['text'];
        final time = newMsg['time'];

        final List current = List.from(myChatsNotifier.value);

        final index = current.indexWhere((c) => c['chat_id'] == chatId);

        if (index != -1) {
          final updatedChat = Map<String, dynamic>.from(current[index]);
          updatedChat['text'] = text;
          updatedChat['time'] = time;

          current.removeAt(index);
          current.insert(0, updatedChat);

          myChatsNotifier.value = current;
        } else {
          getChats();
        }
      },
    )
    .subscribe();
    super.initState();
  }

  Future<void> getChats() async {
    myChatsNotifier.value = await retrieveChats();
  }

  Future<String> uploadGroupPhoto() async {
    XFile? photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (photo == null) return '';
    return photo.path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Spacer(),
            ElevatedButton(
              onPressed: () => showDialog(
                context: context,
                barrierColor: Colors.transparent, 
                builder: (context) {
                  String groupPhoto = '';
                  return StatefulBuilder(
                    builder:(context,setState) => Dialog(
                      backgroundColor: Colors.grey,
                      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        height: MediaQuery.of(context).size.height * 0.92, 
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 61, 61, 61),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Spacer(),
                                const Spacer(),
                                Text('Crea Gruppo', style: TextStyle(color: Colors.white, fontFamily: 'inter',fontSize: 30),),
                                const Spacer(),
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Colors.white,
                                    size: 25,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15,),
                            GestureDetector(
                              onTap: () async {
                                groupPhoto = await uploadGroupPhoto();
                                setState(() => ());
                              },
                              child: CircleAvatar(
                                backgroundColor: Colors.black,
                                minRadius: 43,
                                child: groupPhoto == ''
                                    ? Icon(Icons.person, color: Colors.white, size: 35)
                                    : ClipOval(
                                        child: Image.file(
                                          File(groupPhoto),
                                          width: 86,
                                          height: 86,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 15,),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 15.0),
                              child: MyTextfield(controller: groupnameController, hintText: 'Nome Gruppo'),
                            ),
                            const SizedBox(height: 25,),
                            Text('Inserisci persone:', style: TextStyle(color: Colors.white, fontFamily: 'inter',fontSize: 30),),
                            const SizedBox(height: 10,),
                            Expanded(
                              child: persons
                            ),
                    
                            SizedBox(height: 10,),
                    
                            ElevatedButton(
                              onPressed: () {
                                createGroupChat(groupnameController.text, persons.idChoosen, groupPhoto);
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap, 
                                backgroundColor: Colors.white,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("CREA", style: TextStyle(color: Colors.black, fontFamily: 'inter', fontSize: 13),),
                                  Icon(CupertinoIcons.arrow_right, color: Colors.black, size: 20,)
                                ],
                              )
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap, 
                backgroundColor: Colors.white,
              ),
              child: Text("Nuovo gruppo", style: TextStyle(color: Colors.black, fontFamily: 'inter', fontSize: 11),)
            )
          ],
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(2),
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: FutureBuilder(
          future: initChats,
          builder: (context, asyncSnapshot) {
            if(asyncSnapshot.connectionState==ConnectionState.waiting){
              return const Center(child: CircularProgressIndicator(color: Colors.white,),);
            }
            return ValueListenableBuilder<List<dynamic>>(
              valueListenable: myChatsNotifier,
              builder: (context, myChats, _) {
                if (myChats.isEmpty) {
                  return const Center(
                    child: Text('Non hai ancora chattato con qualcuno, sbrigati!', style: TextStyle(color: Colors.white, fontFamily: 'inter')),
                  );
                }
            
                return ListView.builder(
                  itemCount: myChats.length,
                  itemBuilder: (context, index) {
                    final conv = myChats[index];
                    final type = conv['type'] as String? ?? '';
                    final chatId = conv['chat_id'] as String? ?? '';
                    final lastMessage = conv['text'] as String? ?? '';
                    final timeLastMessage = conv['time'] != null
                        ? DateTime.tryParse(conv['time'] as String)?.toLocal()
                        : null;

                    return Column(
                      children: [
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            splashColor: Colors.grey.withAlpha(100),
                            highlightColor: Colors.grey.withAlpha(160),
                            onTap: () {
                              if(type == 'DIRECT'){
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, secondaryAnimation) => DirectChatPage(chatId: chatId, recieverId: conv['user_id'] ?? '', username:conv['username'], imagePath: conv['profile_image'] ?? ''),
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
                                );
                              }
                              else{
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, secondaryAnimation) => GroupChatPage(groupName: conv['name'] ?? 'Gruppo senza nome', referencingPhoto: conv['referencing_photo'] ?? '', chatId: chatId,),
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
                                );
                              }
                            },
                            child: type == 'DIRECT'
                                ? DirectChatLook(
                                    username: conv['username'] ?? 'Unknown',
                                    chatId: chatId,
                                    userId: conv['user_id'] ?? '',
                                    lastMessage: lastMessage,
                                    timeLastMessage: timeLastMessage,
                                    imagePath: conv['profile_image'] ?? '',
                                    notifier: widget.notifier,
                                    lastImageofLastMessage: conv['image'],
                                  )
                                : GroupChatLook(
                                    name: conv['name'] ?? 'Gruppo senza nome',
                                    referencingPhoto: conv['referencing_photo'] ?? '',
                                    chatId: chatId,
                                    lastMessage: lastMessage,
                                    timeLastMessage: timeLastMessage,
                                    notifier: widget.notifier,
                                    lastImageofLastMessage: conv['image'],
                                  ),
                          ),
                        ),
                        const Divider(thickness: 0.3, indent: 10, endIndent: 10),
                      ],
                    );
                  },
                );
              },
            );
          }
        ),
      ),
    );
  }
}


