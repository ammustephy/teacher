
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:teacher/Screen/HomePage.dart';
import 'package:teacher/Screen/Logins.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  static const String _tokenKey = 'userToken';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        await Future.delayed(const Duration(milliseconds: 500));
        _checkLoginAndNavigate();
      }
    });
  }

  Future<void> _checkLoginAndNavigate() async {
    final token = await _secureStorage.read(key: _tokenKey);
    if (token != null && token.isNotEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) =>  MainScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) =>  LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Lottie.asset(
          'Assets/Animations/Loading.json',
          controller: _controller,
          width: 150, height: 150,
          repeat: false,
          // frameRate: FrameRate.max,
          onLoaded: (composition) {
            _controller.duration = composition.duration;
            _controller.forward();
            Future.delayed(const Duration(seconds: 2), () {
              if (!_controller.isAnimating && _controller.isCompleted) {
                // done
              } else {
                _controller.animateTo(1.0,
                    duration: const Duration(milliseconds: 500));
              }
            });
          },
        ),
      ),
    );
  }
}