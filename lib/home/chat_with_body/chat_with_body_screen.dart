import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/utils/global_constants.dart';
import 'package:http/http.dart' as http;
import '../../utils/api_urls.dart';
import 'chat_screen_buddy.dart';

class ChatWithBodyScreen extends StatefulWidget {
  const ChatWithBodyScreen({super.key});

  @override
  State<ChatWithBodyScreen> createState() => _ChatWithBodyScreenState();
}

class _ChatWithBodyScreenState extends State<ChatWithBodyScreen> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callSelectRandomUserAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF00C6FF), // Light blue
              Color(0xFF0072FF), // Deep blue
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 60),
            const Text(
              'Connecting your\nFriend',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),
            Image.asset(
              'assets/images/dog.png', // Make sure this path matches your file
              height: 270,
              fit: BoxFit.cover,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  //Get.to(ChatScreenBuddy());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF455F94),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'CANCEL',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> callSelectRandomUserAPI() async{
    var url = Uri.parse('${ApiUrls.selectRandomUserURL}?user_id=${GlobalConstants.userId}');
   // print('selectRandomUser URL $url');

    var response = await http.get(url);
  //  print("selectRandomUser RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {

        Future.delayed(Duration(milliseconds: 100), () {
          Get.to(() => ChatScreenBuddy(
            randomUserId : map['random_user'].toString(),
            randomUserName: map['username'].toString(),
            randomUserAvatar: map['avatar'].toString(),
          )
          );
        });



      }

     /* setState(() {
      });*/


    }
  }
}
