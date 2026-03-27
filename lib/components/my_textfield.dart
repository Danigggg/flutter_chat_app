import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MyTextfield extends StatelessWidget{
  const MyTextfield({
    super.key,
    required this.controller, 
    this.iconPrefix, 
    required this.hintText, this.maxLetters, this.thickness, this.width = 400, this.onSubmitted, this.focusNode, this.onTextChanged, this.isDeletable});
  final String hintText;
  final TextEditingController controller;
  final IconData? iconPrefix;
  final bool? isDeletable;
  final int? maxLetters;
  final double? thickness;
  final double width;
  final Function(String )? onSubmitted;
  final FocusNode? focusNode;
  final Function(String)? onTextChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 50,
      child: TextField(
        focusNode: focusNode,
        onSubmitted: (value) {
          if (onSubmitted != null) onSubmitted!(value); // call the callback
        },
        onChanged: onTextChanged,
        maxLength: maxLetters,
        decoration: InputDecoration(
          counterText: "",
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.white.withAlpha(80), fontFamily: 'inter'),
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))), 
          prefixIcon: iconPrefix != null ? Icon(iconPrefix, color: Colors.white): null,
          suffixIcon: isDeletable == true
            ? ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) {
                  if (value.text.isEmpty) return SizedBox.shrink();

                  return IconButton(
                    onPressed: () {controller.clear(); onTextChanged!(controller.text);},
                    icon: Icon(CupertinoIcons.xmark_circle, color: Colors.white),
                  );
                },
              )
            : null,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Colors.white, width: thickness ?? 3,), 
          ),
        ),
        cursorColor: Colors.white,
        style: TextStyle(color: Colors.white, fontFamily: 'inter'),
        controller:  controller,
        obscureText: false,
        
      ),
    );
  }
}

class MyConfirmPasswordTextField extends StatefulWidget{
  const MyConfirmPasswordTextField({super.key, required this.controller, required this.iconPrefix, required this.hintText, required this.controllerConfirm, required this.hintTextConfirm});
  final TextEditingController controller;
  final TextEditingController controllerConfirm;
  final IconData iconPrefix;
  final String hintText;
  final String hintTextConfirm;

  @override
  State<StatefulWidget> createState() => _MyConfirmPasswordTextField();

}

class _MyConfirmPasswordTextField extends State<MyConfirmPasswordTextField> {
   bool visible = true;
  void switchVisibility(){
    setState(() {
      visible = !visible;
    });
  }
  @override
  Widget build(BuildContext conetxt){
      return Column(
        children: [
          SizedBox(
            width: 400,
            height: 50,
            child: TextField(
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(color: Colors.white.withAlpha(80), fontFamily: 'inter'),
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))), 
                prefixIcon: Icon(widget.iconPrefix, color: Colors.white,),
                suffixIcon: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    child: Icon(visible == true? Icons.visibility : Icons.visibility_off, color: Colors.white,),
                    onTap: () => switchVisibility()
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: Colors.white, width: 3,), // white on focus
                ),
              ),
              cursorColor: Colors.white,
              style: TextStyle(color: Colors.white, fontFamily: 'inter'),
              controller:  widget.controller,
              obscureText: visible,
            ),
          ),
          const SizedBox(height: 10,),
          SizedBox(
            width: 400,
            height: 50,
            child: TextField(
              decoration: InputDecoration(
                hintText:widget.hintTextConfirm,
                hintStyle: TextStyle(color: Colors.white.withAlpha(80), fontFamily: 'inter'),
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))), 
                prefixIcon: Icon(widget.iconPrefix, color: Colors.white,),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: Colors.white, width: 3,), // white on focus
                ),
              ),
              cursorColor: Colors.white,
              style: TextStyle(color: Colors.white, fontFamily: 'inter'),
              controller:  widget.controllerConfirm,
              obscureText: visible,
            ),
          ),
        ],
      );
    }
}

class MyPasswordTextField extends StatefulWidget{
  const MyPasswordTextField({super.key, required this.controller, required this.iconPrefix, required this.hintText});
  final TextEditingController controller;
  final IconData iconPrefix;
  final String hintText;

  @override
  State<MyPasswordTextField> createState() => _MyPasswordTextFieldState();
}

class _MyPasswordTextFieldState extends State<MyPasswordTextField> {
  bool visible = true;
  void switchVisibility(){
    setState(() {
      visible = !visible;
    });
  }
  @override
  Widget build(BuildContext conetxt){

    return SizedBox(
      width: 400,
      height: 50,
      
      child: TextField(
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(color: Colors.white.withAlpha(80), fontFamily: 'inter'),
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))), 
          prefixIcon: Icon(widget.iconPrefix, color: Colors.white,),
          suffixIcon: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    child: Icon(visible == true? Icons.visibility : Icons.visibility_off, color: Colors.white,),
                    onTap: () => switchVisibility()
                  ),
                ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Colors.white, width: 3,), // white on focus
          ),
        ),
        cursorColor: Colors.white,
        style: TextStyle(color: Colors.white, fontFamily: 'inter'),
        controller:  widget.controller,
        obscureText: visible,
      ),
    );
  }
}