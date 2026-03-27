import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:just_chatting_front_end/components/app_widgets.dart';
import 'package:just_chatting_front_end/components/my_dialog.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/pages/auth_gate.dart';

class GearPage extends StatefulWidget{
  GearPage({super.key, required this.id, required this.logout, required this.eliminateAccount});
  final void Function(BuildContext context) logout;
  final void Function(BuildContext context) eliminateAccount;
  final String id;
  final ImagePicker picker = ImagePicker();

  @override
  State<GearPage> createState() => _GearPageState();
}

class _GearPageState extends State<GearPage> {

  Future<void> uploadPhoto() async {
    XFile? photo = await widget.picker.pickImage(source: ImageSource.gallery);
    if (photo == null) return;

    final token = await loadToken("accessToken");

    final uri = Uri.parse('http://10.0.2.2:3000/api/changePhoto');

    final request = http.MultipartRequest('POST', uri)
    ..headers['Authorization'] = 'Bearer $token'
    ..files.add(await http.MultipartFile.fromPath('photo', photo.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString(); 
      final data = jsonDecode(responseBody);
      AuthGate.imagePath = data['url'];

      setState(() {
        
      });
    } else {
      final refreshToken = await loadToken("refreshToken");
      final tokenUri = Uri.parse("http://10.0.2.2:3000/token");

      final tokenResponse = await http.post(
        tokenUri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"token": refreshToken}),
      );

      if (tokenResponse.statusCode == 200) {
        final newToken = jsonDecode(tokenResponse.body)['accessToken'];
        await saveToken("accessToken", newToken);
        await uploadPhoto();
      } else {
        print("Failed to refresh token: ${tokenResponse.body}");
      }
    }
  }

  Future<String> getPhoto() async{
    String? response = await getImage(AuthGate.id!) ?? '';
    return response;
  }

  void showDeleteAccDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => MyDialog(
        title: 'Attenzione',
        message: "Eliminare un account è un'azione irreversibile.",
        buttons: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Annulla',
                    style: TextStyle(
                      color: Colors.black,
                      fontFamily: 'inter',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 10),

              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.eliminateAccount(context);
                  }, 
                    
                  child: Text(
                    'Conferma',
                    style: TextStyle(
                      color: Colors.red,
                      fontFamily: 'inter',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getPhoto(),
      builder: (context, asyncSnapshot) {

        if(asyncSnapshot.connectionState == ConnectionState.waiting){
          return Scaffold(
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.black,
              title: Text("Impostazioni", style: TextStyle(color: Colors.white, fontFamily: 'inter', fontSize: 30),),
            ),
            body: Container(color:Colors.black, child: const Center(child: CircularProgressIndicator(color: Colors.white,),)),
          );
        }
        if(asyncSnapshot.hasError){
          return Scaffold(
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.black,
              title: Text("Impostazioni", style: TextStyle(color: Colors.white, fontFamily: 'inter', fontSize: 30),),
            ),
            body: Container(color:Colors.black, child: const Center(child: CircularProgressIndicator(color: Colors.white,),)),
          );
        }
        AuthGate.imagePath = asyncSnapshot.data!;
        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.black,
            title: Text("Impostazioni", style: TextStyle(color: Colors.white, fontFamily: 'inter', fontSize: 30),),
          ),
          
          body: SafeArea(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child: Column(
                children: [
                  SizedBox(height: 15),
                  GestureDetector(
                    onTap: () => uploadPhoto(),
                    child: AppWidgets.profilePhoto(AuthGate.imagePath ?? '', 65)
                  ),
                  SizedBox(height: 17),
                  Text(
                    AuthGate.username!,
                    style: TextStyle(
                      fontFamily: 'inter',
                      color: Colors.white,
                      fontSize: 25,
                    ),
                  ),
                  SizedBox(height: 25),
        
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          SettingsGroup(items: [
                            SettingsItem(Icons.key, Colors.white, "Account", "", (){}),
                          ]),
                          const Spacer(),
                          SettingsGroup(items: [
                            SettingsItem(Icons.logout, Colors.red, "Esci", "", () => widget.logout(context)),
                            SettingsItem(CupertinoIcons.delete_solid, Colors.redAccent, "Elimina Account", "", () => showDeleteAccDialog(context)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        );
      }
    );
  }
}

class SettingsGroup extends StatelessWidget {
  final List<SettingsItem> items;

  const SettingsGroup({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 90, 90, 90),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isLast = index == items.length - 1;
            return Column(
              children: [
                _buildTile(item),
                if (!isLast)
                  const Divider(
                    height: 1,
                    indent: 0,
                    thickness: 0.8,
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTile(SettingsItem item) {
  return GestureDetector(
    onTap: item.actionOnTouch,
    child: ListTile(
      leading: Icon(item.icon, color: item.color, size: 22),
      title: Text(
        item.title,
        style: const TextStyle(fontSize: 15, fontFamily: 'inter', color: Colors.white),
      ),
      subtitle: item.subtitle.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                item.subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF8E8E93)
                ),
              ),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.white),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
  );
}

}

class SettingsItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Function() actionOnTouch;

  SettingsItem(this.icon, this.color, this.title, this.subtitle, this.actionOnTouch);
}