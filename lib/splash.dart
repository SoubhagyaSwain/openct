import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/onboarding.dart';
import 'package:openct/set_profile.dart';
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard.dart';
import 'login.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Timer(const Duration(seconds: 2), () {
      checkLoginStatus();
    });

  }

  void checkLoginStatus() async{
   // Get.offAll(() => const OnboardingScreen());

    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isLoggedIn = prefs.getBool(SharedPrefs.loginStatus);
    bool? isSkipped = prefs.getBool(SharedPrefs.skipStatus);

 //   print('SKIP STATUS : $isSkipped');

    if(isSkipped==null ){
      Get.offAll(() => const OnboardingScreen());
    } else{
      if(!isSkipped){
        Get.offAll(() => const OnboardingScreen());
      }else{
        if(isLoggedIn==null ){
          Get.offAll(() => const Login());
        }else{
          if(isLoggedIn){
            Get.offAll(() => const Dashboard());
           // Get.offAll(() => const ProfileSetupScreen(phone:'8500218730'));
          }else{
            Get.offAll(() => const Login());
          }
        }
      }
    }


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child:
          Image.asset(
            'assets/images/splash.png',
            height: 500,
            width: 500,
          ),
        ),
      ),
    );
  }
}
