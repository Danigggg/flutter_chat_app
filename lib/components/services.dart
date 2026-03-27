// ignore: depend_on_referenced_packages
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:just_chatting_front_end/pages/auth_gate.dart';

Future<void> saveToken(String key, String value) async {
  await FlutterSecureStorage().write(key : key, value: value);
}
Future<String?> loadToken(String key) async {
  String? result = await FlutterSecureStorage().read(key: key);
  return result;
}
void deleteToken(String key) async {
  await FlutterSecureStorage().delete(key: key);
}

Future<String?> requestID() async{
  try{
    var accessToken = await loadToken('accessToken');
    var url = Uri.parse('http://10.0.2.2:3000/loginJWT');
    final response = await http.post(url, headers: {
      'Authorization': 'Bearer $accessToken',
    });
        
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['id'];
    }

    if(response.statusCode != 200){
      var refreshToken = await loadToken('refreshToken');
      var url2 = Uri.parse('http://10.0.2.2:3000/token');
      final response2 = await http.post(url2, headers: {
        'Content-Type': 'application/json',
      },
        body: jsonEncode({'token': refreshToken})
      );
          
      if(response2.statusCode == 200){
        final data = jsonDecode(response2.body);
        accessToken = data['accessToken'];
        var url = Uri.parse('http://10.0.2.2:3000/loginJWT');
        final response = await http.post(url, headers: {
          'Authorization': 'Bearer $accessToken',
        });

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return data['id'];
        }
      }
    }

  }
  catch(e){
    print(e);
  }
  return null;
}


Future<String?> getMyUsername() async {
  String? token = await loadToken('accessToken');
  if(token == null) return '';

  var uri = Uri.parse("http://10.0.2.2:3000/api/getMyUsername");
  var response = await http.get(uri, headers: {
    'Authorization': 'Bearer $token',
  },);
  if(response.statusCode == 200){
    return json.decode(response.body)["username"];
  }
  else{
    String? refreshToken = await loadToken('refreshToken');
    var uri = Uri.parse("http://10.0.2.2:3000/token");
    final response2 = await http.post(uri, headers: {
      'Content-Type': 'application/json',
    },
      body: jsonEncode({'token': refreshToken})
    );
    if(response2.statusCode == 200){
      final data = jsonDecode(response2.body);
      final accessToken = data['accessToken'];
      await saveToken('accessToken', accessToken);
      var url = Uri.parse('http://10.0.2.2:3000/api/getMyUsername');
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $accessToken',
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['username'];
      }
    }
  }
  
  return '';
}

Future<String?> getUsername(String id) async {
  String? token = await loadToken('accessToken');
  if (token == null) return '';

  var uri = Uri.parse("http://10.0.2.2:3000/api/getUsername");

  var response = await http.post(
    uri,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'id': id}),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body)["username"];
  } 
  else {
    String? refreshToken = await loadToken('refreshToken');

    var refreshUri = Uri.parse("http://10.0.2.2:3000/token");

    final response2 = await http.post(
      refreshUri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'token': refreshToken}),
    );

    if (response2.statusCode == 200) {
      final data = jsonDecode(response2.body);
      final accessToken = data['accessToken'];
      await saveToken('accessToken', accessToken);

      final retryResponse = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'id': id}),
      );

      if (retryResponse.statusCode == 200) {
        final data = jsonDecode(retryResponse.body);
        return data['username'];
      }
    }
  }

  return '';
}

  Future<List<Map<String,String>>> fetchOfflineUsers() async {
    final uri = Uri.parse("http://10.0.2.2:3000/api/users");
    final response = await http.get(uri);
    final data = json.decode(response.body);

    var users = (data['query'] as List)
    .map<Map<String, String>>((x) => {
          "id": x["id"].toString(),
          "username": x["username"].toString(),
        })
    .where((e) => e['id'] != AuthGate.id)
    .toList();

    return users;
  }


Future<String?> getImage(String id) async{
  final response = await http.post(
  Uri.parse("http://10.0.2.2:3000/api/getImageProfile"),
    headers: const {'Content-Type': 'application/json'},
    body: jsonEncode({"user_id": id}),
  );

  if(response.statusCode == 200){
    var data = jsonDecode(response.body);
    return data['profile_image'];
  }
  return '';
}

Future<void> insertFCMtoken(String fcmToken)async{
  String? token = await loadToken('accessToken');
  if(token == null) return ;

  var uri = Uri.parse("http://10.0.2.2:3000/api/insertFCMToken");
  var response = await http.post(uri, headers: {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  },
    body: jsonEncode({"fcm_token": fcmToken})
  );

  if(response.statusCode == 200) return;
  
  String? refreshToken = await loadToken('refreshToken');
  uri = Uri.parse("http://10.0.2.2:3000/token");
  
  final response2 = await http.post(uri, headers: {
  'Content-Type': 'application/json',
  },
    body: jsonEncode({'token': refreshToken})
  );

  if(response2.statusCode == 200){
    final data = jsonDecode(response2.body);
    final accessToken = data['accessToken'];
    await saveToken('accessToken', accessToken);

    uri = Uri.parse('http://10.0.2.2:3000/api/insertFCMToken');
    await http.post(uri, headers: {
      'Authorization': 'Bearer $accessToken',
      'Content-Type': 'application/json',
    },
      body: jsonEncode({"fcm_token":fcmToken})
    );

  }
}

Future<void> deleteFCMtoken()async{
  String? token = await loadToken('accessToken');
  if(token == null) return ;

  var uri = Uri.parse("http://10.0.2.2:3000/api/deleteFCMToken");
  var response = await http.post(uri, headers: {
    'Authorization': 'Bearer $token',
  },);

  if(response.statusCode == 200) return;
  
  String? refreshToken = await loadToken('refreshToken');
  uri = Uri.parse("http://10.0.2.2:3000/token");
  
  final response2 = await http.post(uri, headers: {
  'Content-Type': 'application/json',
  },
    body: jsonEncode({'token': refreshToken})
  );

  if(response2.statusCode == 200){
    final data = jsonDecode(response2.body);
    final accessToken = data['accessToken'];
    await saveToken('accessToken', accessToken);
    uri = Uri.parse('http://10.0.2.2:3000/api/deleteFCMToken');
    final response = await http.post(uri, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['username'];
    }
  }
}

Future<void> sendMessage(String content, String chatId, String name, TextEditingController controller, String type, String image) async {
  if (content.isEmpty) return;

  Future<void> send(String token) async {
    final time = DateTime.now().toUtc().toIso8601String();
    final uri = Uri.parse("http://10.0.2.2:3000/api/sendMessage");

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "text": content,
        "time": time,
        "chat_id": chatId,
        if (type == 'DIRECT') "receiver_name": name,
        if (type != 'DIRECT') "groupName": name,
        "image" : image
      }),
    );

    if (response.statusCode == 200) {
      controller.clear();
    } else if (response.statusCode == 400) {
      final refreshToken = await loadToken("refreshToken");
      final tokenUri = Uri.parse("http://10.0.2.2:3000/token");

      final tokenResponse = await http.post(
        tokenUri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"token": refreshToken}),
      );

      if (tokenResponse.statusCode == 200) {
        final newToken = jsonDecode(tokenResponse.body)['accessToken'];
        saveToken("accessToken", newToken);
        await send(newToken);
      } else {
        print("Failed to refresh token: ${tokenResponse.body}");
      }
    } else {
      print("Send message failed: ${response.statusCode} ${response.body}");
    }
  }

  final accessToken = await loadToken("accessToken");
  await send(accessToken!);
}
Future<List<dynamic>> getMessagesChatGroup(String chatId) async {
final accessToken = await loadToken("accessToken");
  var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/getMessagesInChat'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    },
    body: jsonEncode({'chat_id':chatId})
  );
  if(response.statusCode == 200){
    var data = jsonDecode(response.body);
    return data['query'];
  }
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
      var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/getMessagesInChat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'chat_id':chatId})
    );

    if(response.statusCode == 200){
      var data = jsonDecode(response.body);
      return data['query'];
    }
  }

  
  return [];
}

Future<List<dynamic>> getMessagesChat(String chatId, String type) async {
  final accessToken = await loadToken("accessToken");
  var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/getMessagesInChat'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    },
    body: jsonEncode({'chat_id':chatId, "type":type})
  );
  if(response.statusCode == 200){
    var data = jsonDecode(response.body);
    return data['query'];
  }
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
      var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/getMessagesInChat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'chat_id':chatId, "type":type})
    );

    if(response.statusCode == 200){
      var data = jsonDecode(response.body);
      return data['query'];
    }
  }

  
  return [];
}


String formatChatTime(DateTime time) {
  return DateFormat('HH:mm').format(time);
}
  


String formatTime(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return "$hour:$minute";
}

String formatDateHeader(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  if (date == today) return "Oggi";
  if (date == yesterday) return "Ieri";

  return "${date.day}/${date.month}/${date.year}";
}


Future<void> uploadPhoto() async {
  XFile? photo = await ImagePicker().pickImage(source: ImageSource.gallery);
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

Future<void> sendMessageWithPhoto(
  String content,
  String chatId,
  String name,
  TextEditingController controller,
  String type,
  String profileImage,
  XFile? photo,
) async {
  final token = await loadToken("accessToken");
  final time = DateTime.now().toUtc().toLocal().toIso8601String();

  if (photo != null) {
    final uri = Uri.parse('http://10.0.2.2:3000/api/sendMessage');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['text'] = content
      ..fields['time'] = time
      ..fields['chat_id'] = chatId
      ..fields[type == 'DIRECT' ? 'receiver_name' : 'groupName'] = name
      ..fields['image'] = profileImage
      ..files.add(await http.MultipartFile.fromPath('photo', photo.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      controller.clear();
      print("Message with photo sent successfully");
    } else {
      print("Failed to send message with photo: ${response.statusCode}");
    }
  } else {

    final uri = Uri.parse("http://10.0.2.2:3000/api/sendMessage");
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "text": content,
        "time": time,
        "chat_id": chatId,
        if (type == 'DIRECT') "receiver_name": name,
        if (type != 'DIRECT') "groupName": name,
        "image": profileImage,
      }),
    );

    if (response.statusCode == 200) {
      controller.clear();
    } else {
      print("Failed to send message: ${response.statusCode}");
    }
  }
}


Future<String?> retrieveChatId(String userToFind) async{
  final accessToken = await loadToken("accessToken");
  var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/retrieveChatId'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    },
    body: jsonEncode({'recieverId':userToFind})
  );
  if(response.statusCode == 200){
    var data = jsonDecode(response.body);
    return data['chat_id'];
  }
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
      var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/retrieveChatId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'recieverId':userToFind})
    );

    if(response.statusCode == 200){
      var data = jsonDecode(response.body);
      return data['chat_id'];
    }
  }
    return null;
}

Future<String?> makeDirectChat(String recieverId) async{
  final accessToken = await loadToken("accessToken");
  var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/makeDirectChat'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    },
    body: jsonEncode({'recieverId':recieverId})
  );
  if(response.statusCode == 200){
    var data = jsonDecode(response.body);
    return data['chat_id'];
  }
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
      var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/makeDirectChat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'recieverId':recieverId})
    );

    if(response.statusCode == 200){
      var data = jsonDecode(response.body);
      print(data);
      return data['chat_id'];
    }
  }
    return null;
}

Future<void> createGroupChat(String name, List<String> membersIds, String photoPath) async{
  if(name.isEmpty) return;
  if(membersIds.isEmpty) return;

  var token = await loadToken('accessToken');
  membersIds.add(AuthGate.id!);
  final time = DateTime.now().toUtc().toIso8601String();
  final uri = Uri.parse('http://10.0.2.2:3000/api/createGroup');
  var request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['name'] = name
      ..fields['members'] = jsonEncode(membersIds)
      ..fields['time'] = time;

  if(photoPath.isNotEmpty){
    request.files.add(
      await http.MultipartFile.fromPath('photo', photoPath),
    );
  }
  final response = await request.send().timeout(
    Duration(seconds: 15),
    onTimeout: () {
      throw Exception('Request timed out');
    },
  );
  if(response.statusCode != 200){
    final refreshToken = await loadToken("refreshToken");
    final tokenUri = Uri.parse("http://10.0.2.2:3000/token");
    final tokenResponse = await http.post(
      tokenUri,
      headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"token": refreshToken}),
    );
    if(tokenResponse.statusCode == 200){
      final newToken = jsonDecode(tokenResponse.body)['accessToken'];
      await saveToken("accessToken", newToken);
      final request2 = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $newToken'
      ..fields['name'] = name
      ..fields['members'] = jsonEncode(membersIds)
      ..fields['time'] = time;
      if(photoPath.isNotEmpty){
        request2.files.add(
          await http.MultipartFile.fromPath('photo', photoPath),
        );
      }
      await request2.send();
    }
  }
}

Future<List<dynamic>> retrieveChats() async {
  var url = Uri.parse("http://10.0.2.2:3000/api/getMyChats");
  var token = loadToken('accessToken'); 

  final response = await http.get(
    url,
    headers: {'Authorization': 'Bearer $token'},
  );

  if (response.statusCode == 200) {
    var data = json.decode(response.body);
    List chats = data['query'] ?? [];

    chats.sort((a, b) {
      String timeA = a['time'] ?? '';
      String timeB = b['time'] ?? '';

      if (timeA.isEmpty) return 1;
      if (timeB.isEmpty) return -1;

      return DateTime.parse(timeB).compareTo(DateTime.parse(timeA));
    });
    return chats;
  }
  else{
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
        var response = await http.get(Uri.parse('http://10.0.2.2:3000/api/getMyChats'),
        headers: {
          'Authorization': 'Bearer $newToken',
        },
      );

      if(response.statusCode == 200){
        var data = json.decode(response.body);
        List chats = data['query'] ?? [];

        chats.sort((a, b) {
          String timeA = a['time'] ?? '';
          String timeB = b['time'] ?? '';

          if (timeA.isEmpty) return 1;
          if (timeB.isEmpty) return -1;

          return DateTime.parse(timeB).compareTo(DateTime.parse(timeA));
        });
        return chats;
      }
    }
  }
  return [];
}


Future<void> deleteFCMToken() async {
  var url = Uri.parse("http://10.0.2.2:3000/api/deleteFCMToken");
  var token = loadToken('accessToken'); 

  final response = await http.post(
    url,
    headers: {'Authorization': 'Bearer $token'},
  );

  if (response.statusCode == 200) {

  }
  else{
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
        var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/deleteFCMToken'),
        headers: {
          'Authorization': 'Bearer $newToken',
        },
      );

      if(response.statusCode == 200){

      }
    }
  }
}


Future<void> deleteAccount() async {
  var url = Uri.parse("http://10.0.2.2:3000/api/deleteAccount");
  var token = loadToken('accessToken'); 
  final response = await http.post(
    url,
    headers: {'Authorization': 'Bearer $token'},
  );

  if (response.statusCode == 200) {

  }
  else{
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
        var response = await http.post(Uri.parse('http://10.0.2.2:3000/api/deleteAccount'),
        headers: {
          'Authorization': 'Bearer $newToken',
        },
      );

      if(response.statusCode == 200){

      }
    }
  }
}