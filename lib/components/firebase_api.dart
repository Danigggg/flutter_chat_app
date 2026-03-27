import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:just_chatting_front_end/components/services.dart';

class FireBaseApi{
  final firebaseMessaging = FirebaseMessaging.instance;
  Future<void> initNotifications() async {
    try {
      await FirebaseMessaging.instance
          .requestPermission()
          .timeout(const Duration(seconds: 1)
      );

      final fcmToken = await FirebaseMessaging.instance
          .getToken();

      if (fcmToken != null) {
        await insertFCMtoken(fcmToken);
      }
    } catch (e) {
      print("init Notifications failed: $e");
    }
  }

}