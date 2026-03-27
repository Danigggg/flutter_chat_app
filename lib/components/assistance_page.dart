import 'package:flutter/material.dart';

class AssistancePage extends StatelessWidget{
  const AssistancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(20),
      child: Text("Assistenza", style: TextStyle(color: Colors.lightGreenAccent, fontFamily: "inter"), textAlign: TextAlign.center,),
    );
  }
}