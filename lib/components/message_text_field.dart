import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_chatting_front_end/components/my_textfield.dart';
import 'package:just_chatting_front_end/components/services.dart' show sendMessageWithPhoto;
import 'package:just_chatting_front_end/pages/auth_gate.dart';
import 'package:permission_handler/permission_handler.dart';

class MessageTextField extends StatelessWidget{
  const MessageTextField({super.key, required this.controller, required this.iconPrefix, required this.hintText, this.thickness, required this.onSubmitted, this.focusNode, required this.chatId, required this.type});
  final String hintText;
  final TextEditingController controller;
  final IconData iconPrefix;
  final double? thickness;
  final Future<void> Function(String content) onSubmitted;
  final FocusNode? focusNode;
  final String chatId;
  final String type;

  Future<void> takeOrPickPhoto(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (_) {
        return SizedBox(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: InlineCameraView(chatId: chatId, type:type),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: TextField(
        onTapOutside: (_) {
          FocusScope.of(context).unfocus();
        },
        focusNode: focusNode,
        onSubmitted: (value) =>onSubmitted(value),
        decoration: InputDecoration(
          counterText: "",
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.white.withAlpha(80), fontFamily: 'inter'),
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)),borderSide: BorderSide(width: 5)), 
          prefixIcon: Icon(iconPrefix, color: Colors.white,),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(onPressed: () => takeOrPickPhoto(context), icon: Icon(Icons.photo_camera, color: Colors.white,)),
              IconButton(onPressed: () => onSubmitted(controller.text), icon: Icon(Icons.send, color: Colors.white,))
            ],
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Colors.white, width: thickness ?? 3,), 
          ),
        ),
        cursorColor: Colors.white,
        style: TextStyle(color: Colors.white, fontFamily: 'inter'),
        controller:  controller,
      ),
    );
  }
}


class InlineCameraView extends StatefulWidget {
  const InlineCameraView({super.key, required this.chatId, required this.type});
  final String chatId;
  final String type;
  @override
  State<InlineCameraView> createState() => _InlineCameraViewState();
}

class _InlineCameraViewState extends State<InlineCameraView> {
  bool loading = true;
  CameraController? controller;
  late List<CameraDescription> cameras;
  CameraLensDirection currentDirection = CameraLensDirection.back;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    await Permission.camera.request();

    cameras = await availableCameras();

    final camera = cameras.firstWhere(
      (c) => c.lensDirection == currentDirection,
    );

    controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller!.initialize();
    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> _switchCamera() async {
    setState(() => loading = true);

    await controller?.dispose();

    currentDirection =
        currentDirection == CameraLensDirection.back
            ? CameraLensDirection.front
            : CameraLensDirection.back;

    final camera = cameras.firstWhere(
      (c) => c.lensDirection == currentDirection,
    );

    controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller!.initialize();
    if (!mounted) return;
    setState(() => loading = false);
  }

  Future<void> pickPhoto() async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) => DisplayPictureScreen(
        image: image!,
        chatId: widget.chatId,
        type: widget.type,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Stack(
      children: [
        SizedBox.expand(
          child: CameraPreview(controller!),
        ),

        Positioned(
            top: 40,
            right: 16,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.cancel,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
        ),

        Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              IconButton(
                onPressed: () => pickPhoto(),
                icon: Icon(Icons.browse_gallery,color: Colors.white, size:28),
              ),
              const SizedBox(width: 30,),
              FloatingActionButton(
                onPressed: () async {
                  XFile photo = await controller!.takePicture();
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.black,
                    builder: (context) => DisplayPictureScreen(
                      image: photo,
                      chatId: widget.chatId,
                      type: widget.type,
                    ),
                  );
                },
                backgroundColor: Colors.white,
                shape: const CircleBorder(),
              ),
              const SizedBox(width: 30,),
              IconButton(
                onPressed: () => _switchCamera(),
                icon: Icon(Icons.flip_camera_ios,color: Colors.white, size:28),
              ),
              const Spacer(),
            ],
          )
        ),
      ],
    );
  }
}


class DisplayPictureScreen extends StatefulWidget {
  final XFile image;
  final String chatId;
  final String type;

  const DisplayPictureScreen({
    super.key,
    required this.image, required this.chatId, required this.type
  });

  @override
  State<DisplayPictureScreen> createState() => _DisplayPictureScreenState();
}

class _DisplayPictureScreenState extends State<DisplayPictureScreen> {
  late TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.file(
              File(widget.image.path),
              fit: BoxFit.contain, 
            ),
          ),
          Positioned(
            top: 40,
            right: 16,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.cancel,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 70,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: MyTextfield(
                      controller: controller,
                      iconPrefix: CupertinoIcons.pencil,
                      hintText: "Scrivi un messaggio",
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => {
                      sendMessageWithPhoto(controller.text,widget.chatId,AuthGate.username!,controller,widget.type,AuthGate.imagePath ?? '', widget.image),
                      Navigator.pop(context),
                      Navigator.pop(context)
                    },
                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}