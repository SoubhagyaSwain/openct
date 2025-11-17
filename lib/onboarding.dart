import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/profile/web_views.dart';
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  List<Map<String, String>> onboardingData = [
    {
      "image": "assets/images/ob1.png",
      "title": "A Safe Space to open up",
    },
    {
      "image": "assets/images/ob2.png",
      "title": "Distress with Anonymous Friend",
    },
    {
      "image": "assets/images/ob3.png",
      "title": "Get Support and Help",
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backColor,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: onboardingData.length,
            itemBuilder: (context, index) => OnboardContent(
              image: onboardingData[index]["image"]!,
              title: onboardingData[index]["title"]!,
            ),
          ),
          Positioned(
            top: 70,
            right: 20,
            child: _currentPage < onboardingData.length - 1
                ? TextButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                backgroundColor: skipBackColor,
                padding: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
              ),
              onPressed: () async{
               // _pageController.jumpToPage(onboardingData.length - 1);
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.setBool(SharedPrefs.skipStatus, true);
                Get.offAll(() => const Login());
              },
              child: Text("SKIP", style: TextStyle(color: appColor, fontSize: 16)),
            )
                : SizedBox(),
          ),
         /* Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                onboardingData.length,
                    (index) => buildDot(index),
              ),
            ),
          ),*/
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                        bottomLeft: Radius.zero,
                        bottomRight: Radius.zero),
                    color: whiteColor),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        onboardingData.length,
                            (index) => buildDot(index),
                      ),
                    ),
                    SizedBox(height: 20,),
                    ElevatedButton(
                      onPressed: () async {
                        if (_currentPage == onboardingData.length - 1) {
                          // Navigate to the next screen
                          SharedPreferences prefs = await SharedPreferences.getInstance();
                          await prefs.setBool(SharedPrefs.skipStatus, true);
                          Get.offAll(() => const Login());
                        } else {
                          _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 115),

                      ),
                      child: Text("PROCEED", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(height: 20,),
                    const Center(
                      child: Text(
                        'By continuing you agree to the',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap : (){
                              Get.to(()=>AppWebViews(
                                  url:ApiUrls.termsAndConditions,
                                  title:'Terms & Conditions'
                              ));
                            },
                            child: const Text(
                              'Terms & Conditions',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54),
                            ),
                          ),
                          const Text(
                            ' and ',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          InkWell(
                            onTap: (){
                              Get.to(()=>AppWebViews(
                                  url:ApiUrls.privacyPolicy,
                                  title:'Privacy Policy'
                              ));
                            },
                            child: const Text(
                              'Privacy Policy',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15,),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDot(int index) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5),
      height: 8,
      width: _currentPage == index ? 20 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.blue : Colors.grey,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class OnboardContent extends StatelessWidget {
  final String image, title;

  const OnboardContent({super.key,
    required this.image,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(image, fit: BoxFit.cover,),
        SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
