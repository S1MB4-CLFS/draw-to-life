import 'package:flutter/material.dart';
import 'native.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Draw to Life',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff5633c6),
      useMaterial3: true,
    ),
    home: const NativeStudio(),
  ),
);
