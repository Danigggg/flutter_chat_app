import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_chatting_front_end/components/my_dialog.dart';
import 'package:just_chatting_front_end/components/my_textfield.dart';
import 'package:just_chatting_front_end/components/services.dart';

class LoginPage extends StatelessWidget{
  LoginPage({super.key, required this.switcher, required this.updateState});
  final Function() updateState;
  final Function() switcher;
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login(BuildContext context) async{
    final url = Uri.parse("http://10.0.2.2:3000/login");

    final data = {
      "username": usernameController.text,
      "password": passwordController.text,
    };
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(data),
    );

    var responseJson = json.decode(response.body);

    if(response.statusCode == 200){
      var data = json.decode(response.body); 
      saveToken("accessToken", data["accessToken"]);
      saveToken("refreshToken", data["refreshToken"]);
      usernameController.text = "";
      passwordController.text = "";
      updateState();
      return;
    }
    if(context.mounted){
      showDialog(
        context: context,
        builder: (ctx) => MyDialog(
          title: "Errore!",
          message: responseJson["message"] ?? "Errore sconosciuto",
        ),
      );
    }

  }

  @override
  Widget build(BuildContext context) {
    return Column(

      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DefaultTextStyle(
          style: TextStyle(fontFamily: "inter", color: Colors.white, fontSize: 44),
          child: const Text("Just Chatting"),
          ),
        SizedBox(height: 20,),
        MyTextfield(controller: usernameController, iconPrefix: CupertinoIcons.person_fill, hintText: "Nome", maxLetters: 25,),
        SizedBox(height: 10,),
        MyPasswordTextField(controller: passwordController, iconPrefix: CupertinoIcons.lock_shield_fill, hintText: "Password",),

        SizedBox(height:20),

        Card(
          color: Colors.white,
          child: SizedBox(
            width:400,
            height: 40,
            child: TextButton(onPressed:() => login(context), child: Text("Accedi", style: TextStyle(fontFamily: 'inter', color: Colors.black),))
          )
        ),

        SizedBox(height: 12,),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Non hai un account?  ", style: TextStyle(color: Colors.white.withAlpha(230), fontFamily: 'inter'),),
            GestureDetector(
              onTap: switcher,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Text("Registrati", style: TextStyle(color: Colors.blueAccent.withAlpha(230), fontFamily: 'inter'),)
              )
            )
          ],
        )
      ],
    );
  }
}