import 'package:flutter/material.dart';
import 'package:just_chatting_front_end/components/my_dialog.dart';
import 'package:just_chatting_front_end/components/services.dart';
import 'package:just_chatting_front_end/pages/home.dart';
import 'package:just_chatting_front_end/pages/login_or_register.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  static String? id;
  static String? username;
  static String? imagePath;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<String?> _authFuture;

  @override
  void initState() {
    super.initState();
    _authFuture = _initializeAuth();
  }

  Future<String?> _initializeAuth() async {
    try {
      final id = await requestID();

      if (id == null) return null;

      final username = await getMyUsername();
      final imagePath = await getImage(id);

      AuthGate.id = id;
      AuthGate.username = username;
      AuthGate.imagePath = imagePath;

      return id;
    } catch (e) {
      debugPrint("Auth init error: $e");
      return null;
    }
  }

  void _refreshAuth() {
    setState(() {
      _authFuture = _initializeAuth();
    });
  }

  Future<void> logOut(BuildContext context) async {
    await deleteFCMToken();
    deleteToken('accessToken');
    deleteToken('refreshToken');
    AuthGate.id = null;
    AuthGate.username = null;
    AuthGate.imagePath = null;

    if (!context.mounted) return;

    setState(() { //this cleans the UI to the login or register page
      _authFuture = Future.value(null);
    });
  }

  Future<void> logOutDueToError(BuildContext context, String message) async {
    await logOut(context);
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => MyDialog(
        title: "Errore!",
        message: message,
      ),
    );
  }

  Future<void> eliminateAccount(BuildContext context) async{
    await deleteAccount();
    deleteToken('accessToken');
    deleteToken('refreshToken');
    AuthGate.id = null;
    AuthGate.username = null;
    AuthGate.imagePath = null;

    if (!context.mounted) return;

    setState(() { //this cleans the UI to the login or register page
      _authFuture = Future.value(null);
    });
  }


  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _authFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.white, fontFamily: 'inter'),
              ),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return Home(
            logout: (ctx) => logOut(ctx),
            logoutError: (msg) => logOutDueToError(context, msg),
            eliminateAccount: (ctx) => eliminateAccount(context),
          );
        }

        return LoginOrRegister(
          updateState: _refreshAuth,
        );
      },
    );
  }
}