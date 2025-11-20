import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/app_theme.dart';
import 'presentation/screens/home_screen.dart'; 

void main() {

  WidgetsFlutterBinding.ensureInitialized();

  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Dark icons for white background
  ));


  runApp(const SevenSeersApp());
}

class SevenSeersApp extends StatelessWidget {
  const SevenSeersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '7 Seers Task',
      debugShowCheckedModeBanner: false, 
      
      
      theme: AppTheme.lightTheme,
      
      
      home: const HomeScreen(),
    );
  }
}