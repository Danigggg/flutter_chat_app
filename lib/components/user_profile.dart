import 'package:flutter/material.dart';

class UserProfile extends StatelessWidget{
  const UserProfile({super.key, required this.username, required this.online});
  final String username;
  final bool online; 

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 37, 37, 37),
        borderRadius: BorderRadius.circular(20)
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person, color: Colors.white, size: 60,),
          const SizedBox(height: 10,),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(username, style: TextStyle(color: Colors.white, fontFamily: 'inter'),overflow: TextOverflow.fade, softWrap: true,),
              SizedBox(width: 8,),
              Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),color: online? Colors.green: Colors.grey), width: 14, height: 14,)
            ],
          ),
        ],
      ),
    );
  }

}