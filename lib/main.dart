import 'package:flutter/material.dart';
import 'home.dart';
import 'theme.dart';

void main() => runApp(const CatoCareApp());

class CatoCareApp extends StatelessWidget {
  const CatoCareApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CatoCare',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const MainShell(),
      );
}
