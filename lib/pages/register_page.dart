import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:just_chatting_front_end/components/my_dialog.dart';
import 'package:just_chatting_front_end/components/my_textfield.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:just_chatting_front_end/components/services.dart';

class RegisterPage extends StatelessWidget {
  RegisterPage({super.key, required this.switcher, required this.updateState});
  final Function() updateState;
  final Function() switcher;

  final TextEditingController usernameController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final TextEditingController confirmPasswordController = TextEditingController();

  void register(BuildContext context) async {
    if (usernameController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => MyDialog(
          title: "Errore!",
          message: "Tutti i campi devono essere compilati.",
        ),
      );
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      showDialog(
        context: context,
        builder: (ctx) => MyDialog(
          title: "Errore!",
          message: "Le password non sono identiche.",
        ),
      );
      return;
    }

    try {
      final data = {
        "username": usernameController.text,
        "password": passwordController.text,
      };

      final url = Uri.parse("http://10.0.2.2:3000/signup");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(data),
      );

      final responseJson = json.decode(response.body);

      if (response.statusCode == 200) {
        await saveToken("accessToken",  responseJson["accessToken"]);
        await saveToken("refreshToken", responseJson["refreshToken"]);
        confirmPasswordController.text = "";
        passwordController.text=  "";
        usernameController.text = "";
        updateState();
        return;
      }
      else{
        if(context.mounted){
        showDialog(
          context: context,
          builder: (ctx) => MyDialog(
            title: "Errore!",
            message: responseJson["message"] ?? "Errore sconosciuto",
          ),
        );}
      }
    }
    catch (e) {
      // ignore: avoid_print
      print(e);
      if(context.mounted){
        showDialog(
          context: context,
          builder: (ctx) => MyDialog(
            title: "Errore!",
            message: "Errore sconosciuto, riprova",
          ),
        );
      }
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
        SizedBox(height: 10),
        MyConfirmPasswordTextField(
          controller: passwordController,
          iconPrefix: CupertinoIcons.lock_shield_fill,
          hintText: "Password",
          hintTextConfirm: "Conferma Password",
          controllerConfirm: confirmPasswordController,
        ),
        SizedBox(height: 10),

        Card(
          color: Colors.white,
          child: SizedBox(
            width:400,
            height: 40,
            child: TextButton(onPressed: () => register(context), child: Text("Registrati", style: TextStyle(fontFamily: 'inter', color: Colors.black),))
          )
        ),

        SizedBox(height: 12,),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Hai un account?  ", style: TextStyle(color: Colors.white.withAlpha(230), fontFamily: 'inter'),),
            GestureDetector(
              onTap: switcher,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Text("Accedi", style: TextStyle(color: Colors.blueAccent.withAlpha(230), fontFamily: 'inter'),)
              )
            )
          ],
        )
      ],
    );
  }
}