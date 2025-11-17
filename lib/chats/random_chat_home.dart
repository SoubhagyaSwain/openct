
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/chats/random_chat_details.dart';
import 'package:http/http.dart' as http;
import '../utils/api_urls.dart';
import '../utils/global_constants.dart';

class RandomChatHome extends StatefulWidget {
  const RandomChatHome({super.key});

  @override
  State<RandomChatHome> createState() => _RandomChatHomeState();
}

class _RandomChatHomeState extends State<RandomChatHome> {

  bool dataLoaded = false;

  final List<Map<String, String>> randomChats = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callRandomFriendsListAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: Colors.grey.shade200,
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Text(
            "Random chats are deleted in 24hrs",
            style: TextStyle(fontSize: 13),
          ),
        ),
        dataLoaded ? randomChats.isNotEmpty ? Expanded(
          child: ListView.builder(
            itemCount: randomChats.length,
            itemBuilder: (context, index) {
              final chat = randomChats[index];
              return GestureDetector(
                onTap: (){
                  Get.to(RandomChatDetails(chat: chat));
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
        ) : const Center(child: Padding(
          padding: EdgeInsets.only(top: 50),
          child: Text('Random Chat is Empty', style: TextStyle(color: Colors.red, fontSize: 20, fontWeight: FontWeight.bold),),
        )) : Center(child: CircularProgressIndicator()),
      ],
    );
  }

  Future<void> callRandomFriendsListAPI() async{
    var url = Uri.parse('${ApiUrls.randomFriendsURL}?user_id=${GlobalConstants.userId}');
   // var url = Uri.parse('${ApiUrls.randomFriendsURL}?user_id=1');
   // print('randomFriendsURL URL $url');

    var response = await http.get(url);
   // print("randomFriendsURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> data = map['random_friends'];

        List<Map<String, String>> loadedChats = data.map<Map<String, String>>((chat) {
          return {
            "name": chat['user_name'] ?? '',
            "message": chat['message'] ?? '',
            "time": chat['chatting_at'] ?? '',
            "avatar": chat['avatar'] ?? '',
            "user_id": chat['user_id'].toString(),
            "id": chat['id'].toString(),
            "random_user_id": chat['random_user_id'].toString(),
            "blocked_by_user": chat['blocked_by_user'].toString(),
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
