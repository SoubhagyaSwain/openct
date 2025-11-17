
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/models/group_members.dart';
import 'package:openct/utils/app_colors.dart';
import 'dart:convert';
import '../../utils/api_urls.dart';
import '../../utils/global_constants.dart';
import 'package:flutter/services.dart';

class GroupDetails extends StatefulWidget {
  final String groupId;
  final String groupName;
  const GroupDetails({super.key, required this.groupId, required this.groupName});

  @override
  State<GroupDetails> createState() => _GroupDetailsState();
}

class _GroupDetailsState extends State<GroupDetails> {

  bool dataLoaded = false;
  String totalMembers = '';
  String adminId = '';
  String groupLink = '';
  List<GroupMembers> allMembersList = [];
  List<GroupMembers> pendingMembersList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callGroupDetailsAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: BackButton(),
        title: Text('Group Info'),
        titleTextStyle: TextStyle(fontSize: 18, color: Colors.black),
        centerTitle: true,
        
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Clipboard.setData(ClipboardData(text: groupLink));
          Get.snackbar('Copied', 'Group join link copied to clipboard');
        },
        icon: Icon(Icons.link, color: Colors.white,),
        label: Text('Copy Link', style: TextStyle(
          color: Colors.white
        ),),
        backgroundColor: Colors.blue,
      ),
      body: dataLoaded ? SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10,),
            Center(
              child: CircleAvatar(
                backgroundImage: AssetImage('assets/images/group_icon.png'), // Replace with real asset
                radius: 56,
              ),
            ),
            SizedBox(height: 5,),
            Center(
              child: Text(widget.groupName, overflow: TextOverflow.ellipsis, maxLines: 1,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24
                ),
              ),
            ),
            Center(
              child: Text('Group . $totalMembers members', overflow: TextOverflow.ellipsis, maxLines: 1,
                style: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 15,
                    color: Colors.black87
                ),
              ),
            ),
            SizedBox(height: 15,),
            Padding(
              padding: const EdgeInsets.fromLTRB(16,10,0,0),
              child: Text('Group Members', overflow: TextOverflow.ellipsis, maxLines: 1,
                style: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                    color: Colors.black
                ),
              ),
            ),
            allMembersList.isNotEmpty ? Container(
              padding: const EdgeInsets.fromLTRB(2,2,2,2),
              margin: const EdgeInsets.fromLTRB(10,10,10,0),
              decoration: const BoxDecoration(
                borderRadius:  BorderRadius.all(Radius.circular(10)),
                color: Colors.white,
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true, // Makes ListView fit its content
                physics: NeverScrollableScrollPhysics(),
                itemCount: allMembersList.length,
                itemBuilder: (context, index) {
                  final member = allMembersList[index];
                  return GestureDetector(
                    onTap: (){
                      // Get.to(FriendChatDetails(name : chat['name']!,avatar : chat['avatar']!,friend_id: chat['friend_id']!));
                    },
                    child: ListTile(
                      leading: ClipOval(
                        child: FadeInImage.assetNetwork(
                          placeholder: 'assets/images/group_icon.png',
                          image: member.avatar,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(member.username,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                      subtitle: member.user_id == adminId
                          ? Text('Admin', style: TextStyle(fontSize: 12, color: Colors.green))
                          : null,
                    ),
                  );
                },
              ),
            ): SizedBox(),
           /* if (pendingMembersList.isNotEmpty && GlobalConstants.userId == adminId) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 0, 0),
                child: Text('Pending Requests',
                  style: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                    color: Colors.black,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: pendingMembersList.length,
                  itemBuilder: (context, index) {
                    final member = pendingMembersList[index];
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
                          title: Text(member.username,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black)),
                          trailing: ElevatedButton(
                            onPressed: () {
                             // acceptMember(member.userId); // <- call function to accept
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
                        ),

                      ],
                    );
                  },
                ),
              )
            ]*/


          ],
        ),
      ): Center(child: CircularProgressIndicator()),
    );
  }



  Future<void> callGroupDetailsAPI() async {
    var url = Uri.parse('${ApiUrls.groupDetailsURL}?group_id=${widget.groupId}');
   // var url = Uri.parse('${ApiUrls.groupDetailsURL}?group_id=1');
   // print('groupDetailsURL URL $url');

    var response = await http.get(url);
   // print("groupDetailsURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);

      totalMembers = map['total_count'].toString();
      adminId = map['group_admin_id'];
      groupLink = map['group_link'];

      List<dynamic> tmList = map['total_members'];
      List<dynamic> pmList = map['pending_members'];

      if (tmList.isNotEmpty){
        allMembersList = tmList.map((data) => GroupMembers.fromJson(data)).toList();
      }

      if (pmList.isNotEmpty){
        pendingMembersList = pmList.map((data) => GroupMembers.fromJson(data)).toList();
      }

      setState(() {
        dataLoaded = true;

      });
    }
  }
}
