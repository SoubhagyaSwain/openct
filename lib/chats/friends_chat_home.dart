import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:openct/chats/friend_requests.dart';
import '../utils/api_urls.dart';
import '../utils/global_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/chats/friend_chat_details.dart';

class FriendsChatHome extends StatefulWidget {
  const FriendsChatHome({super.key});

  @override
  State<FriendsChatHome> createState() => _FriendsChatHomeState();
}

class _FriendsChatHomeState extends State<FriendsChatHome> {
  final List<Map<String, String>> randomChats = [];
  bool dataLoaded = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    friendsListAPI();
  }

  @override
  Widget build(BuildContext context) {
    return dataLoaded ? Column(
      children: [

        Card(

          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          child: GestureDetector(
            onTap: (){
              Get.to(FriendRequests());
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12,12,12,12),
              child: Row(
                children: [
                  Text('Friend Requests',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Spacer(),
                  Icon(Icons.navigate_next_sharp, color: Colors.black87),
                ],
              ),
            ),
          ),
        ),

        randomChats.isNotEmpty ?
        Expanded(
          child: ListView.builder(
            itemCount: randomChats.length,
            itemBuilder: (context, index) {
              final chat = randomChats[index];
              return GestureDetector(
                onTap: (){
                  Get.to(FriendChatDetails(name : chat['name']!,avatar : chat['avatar']!,friend_id: chat['friend_id']!));
                },
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Color(0xFFFFE066),
                        backgroundImage: NetworkImage(chat['avatar']!),
                      ),
                      title: Text(chat['name']!,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Text(chat['message']!),
                      trailing: Text(chat['time']!, style: TextStyle(fontSize: 12)),
                    ),
                    Divider(height: 0),
                  ],
                ),
              );
            },
          ),
        ) : Center(child: Padding(
          padding: EdgeInsets.only(top: 60),
          child: Text('Friends List is Empty', style: TextStyle(color: Colors.red, fontSize: 20, fontWeight: FontWeight.bold),),
        )) ,
      ],
    ) : Center(child: CircularProgressIndicator());
  }

  Future<void> friendsListAPI() async{
    var url = Uri.parse('${ApiUrls.friendsListURL}?user_id=${GlobalConstants.userId}');
  //  var url = Uri.parse('${ApiUrls.friendsListURL}?user_id=159');
    //print('friendsListURL URL $url');

    var response = await http.get(url);
    //print("friendsListURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> data = map['confirm_friends'];

        List<Map<String, String>> loadedChats = data.map<Map<String, String>>((chat) {
          return {
            "name": chat['user_name'] ?? '',
            "message": chat['message'] ?? '',
            "time": chat['chatting_at'] ?? '',
            "avatar": chat['avatar'] ?? '',
            "user_id": chat['user_id'],
            "id": chat['id'].toString(),
            "friend_id": chat['friend_id'],
          };
        }).toList();

        randomChats.addAll(loadedChats);

      }

      setState(() {
        dataLoaded = true;
      });


    }
  }
}
