
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:teacher/Screen/SplashPage.dart';
import 'package:teacher/Service/AuthService.dart';
import 'package:teacher/Service/ThemeProvider.dart';
import 'Screen/HomePage.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => LoginProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(false)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Teacher App',
        home: FutureBuilder<bool>(
          future: Provider.of<LoginProvider>(context, listen: false).checkLoginStatus(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.data == true) {
              return MainScreen();
            } else {
              return SplashPage();
            }
          },
        ),
      ),
    );
  }
}
