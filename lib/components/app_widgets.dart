import 'package:flutter/material.dart';

class AppWidgets {
  static Widget profilePhoto(String path, double sizes) => CircleAvatar(
    radius: sizes,
    backgroundColor: Colors.grey.shade800,
    backgroundImage: path.isNotEmpty
        ? NetworkImage(path)
        : null,
    child: path.isEmpty
        ? Icon(Icons.person, color: Colors.white, size: sizes,)
        : null,
  );

  static Widget onlineDot(ValueNotifier<List<Map<String, String>>> notifier, String id, double size) {
    return ValueListenableBuilder<List<Map<String, String>>>(
      valueListenable: notifier,
      builder: (context, value, child) {
        String status = 'offline';
        for(var x in notifier.value){
          if(x['id'] == id){
            status = 'online';
            break;
          }
        }

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: switch(status){
              'online' => Colors.green,
              'offline' => Colors.grey,
              _ => Colors.grey,
            },
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }
    );
  }
}
