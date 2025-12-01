import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/chats/create_group.dart';
import 'package:openct/chats/friends_chat_home.dart';
import 'package:openct/chats/group_chat_home.dart';
import 'package:openct/chats/join_group.dart';
import 'package:openct/chats/random_chat_home.dart';
import 'package:openct/utils/app_colors.dart';

class ChatScreenHome extends StatefulWidget {
  const ChatScreenHome({super.key});

  @override
  State<ChatScreenHome> createState() => _ChatScreenHomeState();
}

class _ChatScreenHomeState extends State<ChatScreenHome> {

  final List<Map<String, String>> randomChats = [
    {
      "name": "Trio223",
      "message": "Hello",
      "time": "11:26 am",
      "avatar": "https://randomuser.me/api/portraits/lego/1.jpg",
      "color": "0xFFFFE066"
    },
    {
      "name": "Maxie",
      "message": "Hello",
      "time": "11:26 am",
      "avatar": "https://randomuser.me/api/portraits/lego/2.jpg",
      "color": "0xFFFF8B8B"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Chats', style: TextStyle(color: appColor),),
          backgroundColor: Colors.white,
          elevation: 1,
          automaticallyImplyLeading: false,
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'Create Group') {
                  Get.to(CreateGroup());
                /*  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateGroup(),
                    ),
                  ).then(
                        (value) => loadPosts(),
                  );*/
                } else if (value == 'Join Group') {
                  Get.to(JoinGroup());
                }
              },
              itemBuilder: (BuildContext context) {
                return {'Create Group', 'Join Group'}.map((String choice) {
                  return PopupMenuItem<String>(
                    value: choice,
                    child: Text(choice),
                  );
                }).toList();
              },
            ),
      
          ],
          bottom: TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            indicatorColor: Colors.blueAccent,
            tabs: const [
              /*Tab(text: 'Random'),
              Tab(text: 'Friends'),*/
              Tab(text: 'Groups'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            /*RandomChatHome(),
            FriendsChatHome(),*/
            GroupChatHome()
          ],
        ),
      ),
    );
  }
}

