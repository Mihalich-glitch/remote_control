import 'package:flutter/material.dart';
import 'screens/presentation_remote_screen.dart';

/// Главная точка входа приложения
void main() {
  runApp(const PresentationRemoteApp());
}

/// Основной виджет приложения
class PresentationRemoteApp extends StatelessWidget {
  const PresentationRemoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Presentation Remote',
      theme: ThemeData(
        primaryColor: Colors.blue,
        sliderTheme: SliderThemeData(
          activeTrackColor: Colors.blue,
          inactiveTrackColor: Colors.blue[100],
          thumbColor: Colors.blue,
          overlayColor: Colors.blue,
        ),
      ),
      home: const PresentationRemoteScreen(),
    );
  }
}