
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:openct/chats/group_chat_details.dart';

import '../utils/api_urls.dart';
import '../utils/global_constants.dart';

class GroupChatHome extends StatefulWidget {
  const GroupChatHome({super.key});

  @override
  State<GroupChatHome> createState() => _GroupChatHomeState();
}

class _GroupChatHomeState extends State<GroupChatHome> {
   List<Map<String, String>> randomChats = [];
   bool dataLoaded = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    groupsListAPI();
  }

  @override
  Widget build(BuildContext context) {
    return dataLoaded ? randomChats.isNotEmpty ? Column(
      children: [

        Expanded(
          child: ListView.builder(
            itemCount: randomChats.length,
            itemBuilder: (context, index) {
              final chat = randomChats[index];
              return GestureDetector(
                onTap: (){
                  Get.to(GroupChatDetails(name : chat['name'].toString(), id :chat['id'].toString()));
                },
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFFFE066),
                          backgroundImage: AssetImage('assets/images/group_icon.png'),
                        ),
                        title: Text(chat['name']!,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      /*  subtitle: Text(chat['message']!),
                        trailing: Text(chat['time']!, style: TextStyle(fontSize: 12)),*/
                      ),
                    ),
                    Divider(height: 0),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ) :const Center(child: Padding(
      padding: EdgeInsets.only(top: 10),
      child: Text('No Groups', style: TextStyle(color: Colors.red, fontSize: 20, fontWeight: FontWeight.bold),),
    )) : Center(child: CircularProgressIndicator());
  }


  Future<void> groupsListAPI() async{
    var url = Uri.parse('${ApiUrls.groupListURL}?user_id=${GlobalConstants.userId}');
    //  var url = Uri.parse('${ApiUrls.friendsListURL}?user_id=159');
   // print('groupListURL URL $url');

    var response = await http.get(url);
   // print("groupListURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> data = map['comic'];

        List<Map<String, String>> loadedChats = data.map<Map<String, String>>((chat) {
          return {
            "name": chat['title'] ?? '',
            "group_id": chat['group_id'] ?? '',
            "id": chat['id'].toString() ?? '',
            "created_at": chat['created_at'] ?? '',
            "user_id": chat['user_id'],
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
