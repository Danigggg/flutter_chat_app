import 'package:flutter/material.dart';
import 'dart:math';
class MapToColor {
  static final Map<String, Color> map = {};
  static final Random _random = Random();

  Color get(String name){
    if(map.containsKey(name)) return map[name]!;

    int r = _random.nextInt(106);
    int g =  _random.nextInt(106);
    int b =  _random.nextInt(106);

    map[name] = Color.fromARGB(255, r, g, b);

    return map[name]!;
  }
}
