import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_chatting_front_end/components/app_widgets.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/pages/requesting_chat_page.dart';

class Persons extends StatefulWidget{
  const Persons({super.key, required this.notifier, required this.id});
  final ValueNotifier<List<Map<String,String>>> notifier;
  final String id;

  @override
  State<Persons> createState() => _PersonsState();
}

class _PersonsState extends State<Persons> {
  late Future<List<Map<String, String>>> _usersFuture;
  @override
  void initState(){
    _usersFuture = fetchOfflineUsers();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white,),);
          
        }
        if(snapshot.data!.isEmpty){
          return const Center(child: Text('Non ci sono utenti tranne te', style: TextStyle(color: Colors.white, fontFamily: 'inter'),));
        }

        return Container(
          color: Colors.transparent,
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
            children: snapshot.data!.map((entry) {
              return UserPersonWidget(
                id: entry['id']!,
                username: entry['username']!,
                dot: AppWidgets.onlineDot(widget.notifier, entry['id']!, 12),
                notifier: widget.notifier,
              );
            }).toList(),
          ),
        );
      },
    );
  }
}


class UserPersonWidget extends StatefulWidget{
  const UserPersonWidget({super.key, required this.id, required this.username, required this.dot, required this.notifier});
  final String id;
  final String username;
  final ValueNotifier<List<Map<String,String>>> notifier;
  final Widget dot;

  @override
  State<UserPersonWidget> createState() => _UserPersonWidgetState();
}


class _UserPersonWidgetState extends State<UserPersonWidget> {
  late Future<String> _profileImageFuture;

  @override
  void initState() {
    super.initState();
    _profileImageFuture = _fetchProfileImage();
  }

  @override
  void didUpdateWidget(covariant UserPersonWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _profileImageFuture = _fetchProfileImage();
    }
  }

  Future<String> _fetchProfileImage() async {
    final response = await http.post(
      Uri.parse("http://10.0.2.2:3000/api/getImageProfile"),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({"user_id": widget.id}),
    );

    final data = jsonDecode(response.body);

    return data["profile_image"] ?? "";
  }


  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _profileImageFuture,
      builder: (context, snapshot) {
        if(snapshot.connectionState == ConnectionState.waiting){
          return Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white,),
                  SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    Text(
                      widget.username,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'inter',
                      ),
                    ),
                    SizedBox(width: 6),
                    widget.dot
                  ],
                ),
              ],
            ),
          );
        }
       
          final imageUrl = snapshot.data ?? '';

          return GestureDetector (
            onTapDown: (details) {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => RequestingChatPage(recieverId: widget.id,reciverUsername: widget.username,imageURL: snapshot.data?? '',),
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
            },
            child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppWidgets.profilePhoto(imageUrl,36),
                    SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      Text(
                        widget.username,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'inter',
                        ),
                      ),
                      SizedBox(width: 6),
                      widget.dot
                    ],
                  ),
                ],
              ),
            ),
          );
      }
    );
  }
}