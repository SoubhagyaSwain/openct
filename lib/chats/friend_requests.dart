

import 'package:flutter/material.dart';
import 'package:openct/models/friends_list.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/loading_dialog.dart';
import '../utils/app_colors.dart';
import 'dart:convert';
import '../../utils/api_urls.dart';
import '../../utils/global_constants.dart';

class FriendRequests extends StatefulWidget {
  const FriendRequests({super.key});

  @override
  State<FriendRequests> createState() => _FriendRequestsState();
}

class _FriendRequestsState extends State<FriendRequests> {

  bool dataLoaded = false;
  List<FriendsList> friendsList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callFriendRequestListAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: BackButton(),
        title: Text('Friend Requests'),
        titleTextStyle: TextStyle(fontSize: 18, color: Colors.black),
        centerTitle: true,
      ),
      body: dataLoaded ? friendsList.isNotEmpty ? ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: NeverScrollableScrollPhysics(),
        itemCount: friendsList.length,
        itemBuilder: (context, index) {
          final member = friendsList[index];
          return Column(
            children: [
              ListTile(
                leading: ClipOval(
                  child: FadeInImage.assetNetwork(
                    placeholder: 'assets/images/group_icon.png',
                    image: member.avatar,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(member.user_name,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black)),
                trailing: ElevatedButton(
                  onPressed: () {
                    acceptFriendRequest(
                        member.sender_id); // <- call function to accept
                  },
                  child: Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                contentPadding: EdgeInsets.fromLTRB(8,5,8,5),
              ),

            ],
          );
        },
      ) : Center(child: Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text('No Friend Requests', style: TextStyle(
            color: Colors.red, fontSize: 20, fontWeight: FontWeight.bold),),
      )) : Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> callFriendRequestListAPI() async {
    friendsList.clear();
    var url = Uri.parse('${ApiUrls.friendRequestsListURL}?user_id=${GlobalConstants.userId}');
   // var url = Uri.parse('${ApiUrls.friendRequestsListURL}?user_id=159');
   // print('friendRequestsListURL URL $url');

    var response = await http.get(url);
   // print("friendRequestsListURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {

      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> tmList = map['friend_request_list'];
        if (tmList.isNotEmpty) {
          friendsList =
              tmList.map((data) => FriendsList.fromJson(data)).toList();
        }
      }
      setState(() {
        dataLoaded = true;
      });
    }
  }

  Future<void> acceptFriendRequest(String sender_id) async {
    LoadingDialog.newDialog(context);
    var url = Uri.parse('${ApiUrls
        .acceptFriendRequestURL}?random_user_id=$sender_id&user_id=${GlobalConstants
        .userId}');
   // print('acceptFriendRequestURL URL $url');

    var response = await http.get(url);
  //  print("acceptFriendRequestURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      LoadingDialog.closeLoader(context);
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        Get.snackbar('Accepted', 'Friend Request Accepted Successfully.');
        setState(() {
          callFriendRequestListAPI();
        });
      }
    }
  }
}
