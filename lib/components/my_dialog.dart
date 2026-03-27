import 'package:flutter/material.dart';

class MyDialog extends StatelessWidget {
  final String title;
  final String message;
  final List<Widget>? buttons;
  const MyDialog({
    super.key,
    required this.title,
    required this.message,
    this.buttons
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog.adaptive(
      title: Text(title, style: TextStyle(fontFamily: 'inter',color: Colors.red), textAlign: TextAlign.center,),
      content: Text(message, style: TextStyle(fontFamily: 'inter',color: Colors.black),),
      actionsAlignment: MainAxisAlignment.center,
      actions: buttons,
    );
  }
}