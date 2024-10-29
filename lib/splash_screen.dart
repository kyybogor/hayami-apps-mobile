import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    Future.delayed(Duration(seconds: 4), () {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        // builder: (_) => const MyHomePage(title:"Inbound To Do List"),
        builder: (_) => LoginScreen(),
      ));
    });

  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset('assets/images/icon.jpeg'),
      )
      // body: Container(
      //   width: double.infinity,
      //   decoration: const BoxDecoration(
      //     gradient: LinearGradient(
      //       colors: [Colors.blue, Colors.purple],
      //       begin: Alignment.topRight,
      //       end: Alignment.bottomLeft,
      //     )
      //   ),
      //   child: Column(
      //     mainAxisAlignment: MainAxisAlignment.center,
      //     children: const [
      //       Icon(
      //         Icons.home,
      //         size: 80,
      //         color: Colors.white,
      //       ),
      //       SizedBox(height: 20),
      //       Text(
      //         'Hayami',
      //         style: TextStyle(
      //           color: Colors.white,
      //           fontSize: 32,
      //         ),
      //       )
      //     ],
      //   ),
      // )
    );
  }
}