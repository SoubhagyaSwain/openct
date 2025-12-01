import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/chats/chat_screen_home.dart';
import 'package:openct/home/events/events_home.dart';
import 'package:openct/profile/profile_screen.dart';
import 'package:openct/spirit/spirit_screen.dart';
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:openct/utils/global_constants.dart';
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'home/home_screen.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<Widget> _pages = [
   // HomeScreen(),
    EventsHome(),
    SpiritScreen(),
    ChatScreenHome(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadUserDetails();
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Exit App!!"),
            content: Text("Do you want to exit the app?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text("Exit"),
              ),
            ],
          ),
        );

        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _pages[_selectedIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                spreadRadius: 0,
                blurRadius: 20,
                offset: const Offset(0, -4), // Shadow above the bar
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              selectedItemColor: appColor,
              unselectedItemColor: Colors.grey[500],
              showSelectedLabels: true,
              showUnselectedLabels: true,
              backgroundColor: Colors.white,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.self_improvement),
                  label: 'Hive',
                ),
                BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.chat_bubble_fill),
                  label: 'Chats',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      
      
      ),
    );
  }


  Future<void> loadUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    GlobalConstants.userId = prefs.getString(SharedPrefs.userId)!;
    //GlobalConstants.userId = '159';
    GlobalConstants.userName = prefs.getString(SharedPrefs.userName)!;
    GlobalConstants.userImage = prefs.getString(SharedPrefs.userAvatar)!;
    GlobalConstants.userPhone = prefs.getString(SharedPrefs.userPhone)!;
    GlobalConstants.userType = prefs.getString(SharedPrefs.userType)!;

    bool? isTokenUpdated = prefs.getBool(SharedPrefs.firebaseTokenStatus);
    if (isTokenUpdated.isNull) {
      FirebaseMessaging.instance.getToken().then((token) {
      //  print("FCM Token: $token");
        callUpdateFirebaseTokenAPI(token);
      });
    } else {
      if (!isTokenUpdated!) {
        FirebaseMessaging.instance.getToken().then((token) {
        //  print("FCM Token LOGOUT: $token");
          callUpdateFirebaseTokenAPI(token);
        });
      }
    }

  }

  Future<void> callUpdateFirebaseTokenAPI(String? token) async {
    var url = Uri.parse(ApiUrls.fireBaseToken);
   // print('FIREBASE TOKEN URL $url');
    Map requestData = {
      'user_id': GlobalConstants.userId,
      'token': token!,
    };

    String requestBody = json.encode(requestData);
   // print('FIREBASE TOKEN requestBody $requestBody');
    var response = await http.post(url, body: requestBody, headers: {"Content-Type": "application/json"},);

    //print("FIREBASE TOKEN RESPONSE: ${response.body}");
    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool(SharedPrefs.firebaseTokenStatus, true);
      }
    }
  }
}
