import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_chatting_front_end/components/firebase_api.dart';
import 'package:just_chatting_front_end/main.dart';
import 'package:just_chatting_front_end/pages/auth_gate.dart';
import 'package:just_chatting_front_end/pages/gear_page.dart';
import 'package:just_chatting_front_end/pages/my_chats.dart';
import 'package:just_chatting_front_end/pages/persons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class Home extends StatefulWidget{
  const Home({super.key, required this.logout, required this.logoutError, required this.eliminateAccount});
  final void Function(BuildContext context) logout;
  final Function(String message) logoutError;
  final void Function(BuildContext context) eliminateAccount;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool connected = false;
  List<Map<String,String>> users = [];
  ValueNotifier<List<Map<String, String>>> personsNotifier = ValueNotifier([]);
  late RealtimeChannel presenceChannel;
  String imageURL = '';

  int _selectedIndex = 1;

  List<Widget> _widgetOptions = [];


  @override
  void initState() {
    if(!connected){
      initialize();
      updatePresence();
    }
    super.initState();
  }

  void updatePresence(){
    var map = presenceChannel.presenceState();
    users = [];
    for(var x in map){
      if(x.presences.isNotEmpty){
        final id =  x.key;
        if(id != AuthGate.id){
          users.add(
          {
            "id" : id,
          });
        }
      }
    }
    personsNotifier.value = users;
  }

  Future<void> initialize() async {
    presenceChannel = supabase.channel(
      "presence",
      opts: RealtimeChannelConfig(key: AuthGate.id!),
    ) 
    .onPresenceSync((_) => updatePresence())
    .onPresenceJoin((_) => updatePresence())
    .onPresenceLeave((_) => updatePresence());

    presenceChannel.subscribe((status, error) async {
      if (status == RealtimeSubscribeStatus.subscribed) {
        await presenceChannel.track({});
      }
    });

    final response = await http.post(
      Uri.parse("http://10.0.2.2:3000/api/getImageProfile"),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({"user_id": AuthGate.id}),
    );

    final data = jsonDecode(response.body);

    imageURL =  data["profile_image"] ?? "";

    _widgetOptions = [Persons(id: AuthGate.id!, notifier: personsNotifier,),MyChats(notifier: personsNotifier), GearPage(id: AuthGate.id!, logout: widget.logout, eliminateAccount: widget.eliminateAccount,),];
    await FireBaseApi().initNotifications();
    setState(() {
      connected = true;
    });
  }

  @override 
  void dispose(){
    supabase.removeChannel(presenceChannel);
    super.dispose();
  }

  void _onItemTapped(int index){
    setState(() {
      _selectedIndex = index;
    });
  }


  @override 
  Widget build(BuildContext context){
    if(connected == false){
      return Scaffold(
        body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator(color: Colors.white,)),
      ));
    }
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
        child: _widgetOptions.elementAt(_selectedIndex),
      ),

        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Color(0xffAEADB2),
                width: .3,
              ),
            ),
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.black,
            currentIndex: _selectedIndex,
            items:[
              BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.person_2_fill, color: Colors.white,),
              label: ''
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.chat_bubble_2_fill, color: Colors.white,),
                label: ''
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.gear_alt_fill,color:Colors.white),
                label: ''
              ),
            ] ,
            elevation: 0,
            onTap: _onItemTapped,
          ),
        ),
      );
  }
}
