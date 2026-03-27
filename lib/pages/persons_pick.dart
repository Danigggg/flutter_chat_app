import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_chatting_front_end/components/app_widgets.dart';
import 'package:just_chatting_front_end/components/my_textfield.dart';
import 'package:just_chatting_front_end/components/services.dart';

// ignore: must_be_immutable
class PersonsPick extends StatefulWidget{
  PersonsPick({super.key, required this.notifier, required this.id});
  final ValueNotifier<List<Map<String,String>>> notifier;
  final String id;
  List<String> idChoosen = [];

  @override
  State<PersonsPick> createState() => _PersonsState();
}

class _PersonsState extends State<PersonsPick> {
  late Future<List<Map<String, String>>> _usersFuture;

  List<Map<String, String>> _allUsers = [];
  List<Map<String, String>> _filteredUsers = [];


  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _usersFuture = fetchOfflineUsers();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, String>>>(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Non ci sono utenti tranne te',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        _allUsers = snapshot.data!;
        _filteredUsers = _filteredUsers.isEmpty
            ? _allUsers
            : _filteredUsers;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: MyTextfield(
                controller: searchController,
                hintText: 'Cerca',
                iconPrefix: Icons.search,
                onTextChanged: onSearchTextChanged,
                isDeletable: true,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = _filteredUsers[index];

                  return UserPersonWidgetPick(
                    id: user['id']!,
                    username: user['username']!,
                    dot: AppWidgets.onlineDot(
                      widget.notifier,
                      user['id']!,
                      7,
                    ),
                    notifier: widget.notifier,
                    addMe: add,
                    removeMe: remove,
                    selected: widget.idChoosen.contains(user['id']),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void onSearchTextChanged(String text) {
    setState(() {
      if (text.isEmpty) {
        _filteredUsers = _allUsers;
      } else {
        _filteredUsers = _allUsers
            .where((user) => user['username']!
                .toLowerCase()
                .contains(text.toLowerCase()))
            .toList();
      }
    });
  }

  void add(String user) {
    widget.idChoosen.add(user);
    setState(() {
      
    });
  }

  void remove(String user) {
    widget.idChoosen.remove(user);
    setState(() {
      
    });
  }

}


class UserPersonWidgetPick extends StatefulWidget{
  const UserPersonWidgetPick({super.key, required this.id, required this.username, required this.dot, required this.notifier, required this.addMe, required this.removeMe, required this.selected});
  final String id;
  final String username;
  final ValueNotifier<List<Map<String,String>>> notifier;
  final Widget dot;
  final Function(String id) addMe;
  final Function(String id) removeMe;
  final bool selected;

  @override
  State<UserPersonWidgetPick> createState() => _UserPersonWidgetState();
}


class _UserPersonWidgetState extends State<UserPersonWidgetPick> {
  late Future<String> _profileImageFuture;

  @override
  void initState() {
    super.initState();
    _profileImageFuture = _fetchProfileImage();
  }

  @override
  void didUpdateWidget(covariant UserPersonWidgetPick oldWidget) {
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const CircularProgressIndicator(color: Colors.white,),
                  SizedBox(width: 8),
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

          return  GestureDetector (
            onTap: () {
              if(widget.selected){
                widget.removeMe(widget.id);
              }
              else{
                widget.addMe(widget.id);
              }
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.selected? Colors.white: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    AppWidgets.profilePhoto(imageUrl,16),
                    SizedBox(width: 8),
                    Text(
                      widget.username,
                      style: TextStyle(
                        color:  widget.selected? Colors.black: Colors.white,
                        fontSize: 16,
                        fontFamily: 'inter',
                      ),
                    ),
                    SizedBox(width: 6),
                    widget.dot,
                ],
              ),
            ),
          );
      }
    );
  }
}