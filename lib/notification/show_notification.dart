import 'dart:convert';

import 'package:http/http.dart' as http;
import '../utils/api_urls.dart';
import '../utils/global_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShowNotification extends StatefulWidget {
  const ShowNotification({super.key});

  @override
  State<ShowNotification> createState() => _ShowNotificationState();
}

class _ShowNotificationState extends State<ShowNotification> {
/*  final List<Map<String, String>> notifications = const [
    {
      'name': 'pal',
      'action': 'liked your post',
      'time': '8h ago',
      'avatar': 'https://randomuser.me/api/portraits/lego/1.jpg',
    },
    {
      'name': 'Trio',
      'action': 'commented on your post',
      'time': '9h ago',
      'avatar': 'https://randomuser.me/api/portraits/lego/2.jpg',
    },
    {
      'name': 'srinu',
      'action': 'liked your post',
      'time': '7h ago',
      'avatar': 'https://randomuser.me/api/portraits/lego/1.jpg',
    },
  ];*/

  final List<Map<String, String>> notifications = [];
  bool dataLoaded = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    notificationsListAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
            'Notifications', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        leading: const BackButton(color: Colors.black),
        elevation: 0,
      ),
      body: dataLoaded ? notifications.isNotEmpty ? ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(notification['avatar']!),
              // Replace with NetworkImage if needed
              radius: 24,
            ),
            title: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: notification['name'],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  TextSpan(
                    text: ' ${notification['action']}',
                    style: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
            ),
            subtitle: Text(notification['time']!,
                style: const TextStyle(color: Colors.grey)),
          );
        },
      ) : const Center(child: Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text('No Notifications', style: TextStyle(
            color: Colors.red, fontSize: 20, fontWeight: FontWeight.bold),),
      )) : Center(child: CircularProgressIndicator()),
    );
  }


  Future<void> notificationsListAPI() async {
    var url = Uri.parse('${ApiUrls.notificationListURL}?user_id=${GlobalConstants.userId}');
     // var url = Uri.parse('${ApiUrls.notificationListURL}?user_id=159');
   // print('notificationListURL URL $url');

    var response = await http.get(url);
   // print("notificationListURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> data = map['notification_list'];

        List<Map<String, String>> loadedChats = data.map<Map<String, String>>((
            chat) {
          return {
            "name": chat['name'] ?? '',
            "action": chat['message'] ?? '',
            "time": chat['created_at'] ?? '',
            "avatar": chat['avatar'] ?? '',
            "user_id": chat['user_id'],
            "id": chat['id'].toString(),
            "receiver_id": chat['receiver_id'],
            "type": chat['type'],
          };
        }).toList();

        notifications.addAll(loadedChats);

        callNotificationStatusUpdateAPI();
      }

      setState(() {
        dataLoaded = true;
      });
    }
  }


  Future<void> callNotificationStatusUpdateAPI() async {
    var url = Uri.parse(
        '${ApiUrls.notificationStatusUpdateURL}?user_id=${GlobalConstants
            .userId}');
    //  var url = Uri.parse('${ApiUrls.friendsListURL}?user_id=159');
   // print('notificationStatusUpdateURL URL $url');

    var response = await http.get(url);
   // print("notificationStatusUpdateURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {


      }
    }
  }
}
