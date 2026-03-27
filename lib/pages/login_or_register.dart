import 'package:flutter/material.dart';
import 'package:just_chatting_front_end/components/assistance_page.dart';
import 'package:just_chatting_front_end/pages/login_page.dart';
import 'package:just_chatting_front_end/pages/register_page.dart';

class LoginOrRegister extends StatefulWidget{
  const LoginOrRegister({super.key, required this.updateState});
  final Function() updateState;

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  bool login = true;

  void switchPage(){
    setState(() {
      login = !login;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(40),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 32, 30, 30), Colors.black],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(child: login == true? LoginPage(switcher: switchPage, updateState: widget.updateState,) : RegisterPage(switcher: switchPage,updateState: widget.updateState)),

            GestureDetector(
              onTap: () {showDialog(context: context,builder: (BuildContext context) => AssistancePage(),);},
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Align(
                  alignment:Alignment.bottomRight,
                  child: Text("Assistenza", style: TextStyle(color: Colors.lightGreenAccent.withAlpha(230), fontFamily: 'inter'),)
                )
              )
            )

          ],
        ),
      ),
    );
  }
}