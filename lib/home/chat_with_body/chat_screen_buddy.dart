
import 'dart:convert';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/app_colors.dart';
import '../../dashboard.dart';
import '../../profile/web_views.dart';
import '../../utils/api_urls.dart';
import '../../utils/global_constants.dart';
import '../../utils/loading_dialog.dart';
import 'chat_with_body_screen.dart';


class Message {
  final String id;
  final String text;
  final String time;
  final bool isMe;

  Message({required this.id, required this.text, required this.time, required this.isMe});
}

class ChatScreenBuddy extends StatefulWidget {
  final String randomUserId;
  final String randomUserName;
  final String randomUserAvatar;
  const ChatScreenBuddy({super.key, required this.randomUserId, required this.randomUserName, required this.randomUserAvatar});

  @override
  State<ChatScreenBuddy> createState() => _ChatScreenBuddyState();
}

class _ChatScreenBuddyState extends State<ChatScreenBuddy> {

  bool dataLoaded = false;
  bool isFriendRequestSent = false;
  List<Message> _messages = [];

  final TextEditingController _controller = TextEditingController();
  Timer? _timer;

  void _sendMessage() {
    if (_controller.text
        .trim()
        .isEmpty) return;
    callSendChatAPI();
  }

  String _formatTime() {
    final now = TimeOfDay.now();
    final hour = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final period = now.period == DayPeriod.am ? 'am' : 'pm';
    return '${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(
        2, '0')}$period';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadChatsHistory();
    _timer = Timer.periodic(Duration(seconds: 5), (timer) {
      loadChatsHistory(); // fetch every 5 seconds
    });
  }



  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Get.offAll(() => const Dashboard());
        return false; // prevent the default back navigation
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: BackButton(onPressed: (){
            Get.offAll(() => const Dashboard());
          },),
          title: Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(widget.randomUserAvatar),
                // Replace with real asset
                radius: 16,
              ),
              SizedBox(width: 8),
             // Text(widget.randomUserName),
              Expanded(child: Text(widget.randomUserName, overflow: TextOverflow.ellipsis, maxLines: 1,)),
            ],
          ),
          actions: [
            isFriendRequestSent ? SizedBox() : IconButton(
                icon: const Icon(CupertinoIcons.person_add, color: Colors.black),
                onPressed: () {
                  sendFriendRequest();
                }),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'Help') {
                  Get.to(()=>AppWebViews(
                      url:ApiUrls.aboutUs,
                      title:'Help & Support'
                  ));
                } else if (value == 'Report') {
                  showReportDialog(context, 3);
                } else if (value == 'Clear chat') {
                  _showAnimatedDeleteDialog(context);
                }
              },
              itemBuilder: (BuildContext context) {
                return {'Help', 'Report', 'Clear chat'}.map((String choice) {
                  return PopupMenuItem<String>(
                    value: choice,
                    child: Text(choice),
                  );
                }).toList();
              },
            ),

          ],
        ),
        body: Container(
          color: Color(0xFFF9F9F9),
          child: dataLoaded ? Column(
            children: [
              Expanded(
                child: _messages.isNotEmpty ? ListView.builder(
                  padding: EdgeInsets.all(16),
                  reverse: true,
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    return Align(
                      alignment:
                      msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: msg.isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onLongPress: () {
                              showDeleteOptions(context, msg.id, msg.isMe);
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              margin: EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: msg.isMe ? Colors.blue[600] : Colors
                                    .grey[200],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                    color: msg.isMe ? Colors.white : Colors
                                        .black87),
                              ),
                            ),
                          ),
                          Text(
                            msg.time,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    );
                  },
                ) : const Center(child: Text('Start Chatting...')),
              ),
              SafeArea(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  // color: Colors.grey[100],
                  margin: const EdgeInsets.fromLTRB(12,12,12,12),
                  decoration: BoxDecoration(
                    color: Color(0xFFEBE9E9), //#EBE9E9
                    borderRadius: BorderRadius.circular(16),
                    //border: Border.all(color: Colors.white),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(2, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            hintText: "Type a message...",
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),

                      GestureDetector(
                        onTap: openBottomSheet,
                        child: Icon(Icons.playlist_add, color: appColor, size: 35,),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: _sendMessage,
                        child: CircleAvatar(
                          backgroundColor: Colors.blue[600],
                          child: Icon(Icons.send, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ) : Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  void showReportDialog(BuildContext context, int postId) {
    List<String> reportOptions = [
      "Abusive or harassment",
      "Fraud",
      "Hate speech",
      "Nudity",
      "Violence",
      "Something else",
    ];

    String? selectedReason;
    TextEditingController _otherController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Report',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      Divider(),

                      ...reportOptions.map((option) =>
                          RadioListTile<String>(
                            title: Text(option),
                            value: option,
                            groupValue: selectedReason,
                            onChanged: (value) {
                              setState(() {
                                selectedReason = value;
                              });
                            },
                          )),

                      if (selectedReason == "Something else") ...[
                        SizedBox(height: 10),
                        TextField(
                          controller: _otherController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: "Tell us...",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (selectedReason == null) {
                              Get.snackbar("Error", "Please select a reason");
                            } else {
                              BuildContext dialogContext = context;
                              Navigator.pop(context);


                              await Future.delayed(Duration(milliseconds: 300));
                              callReportPostAPI(
                                  dialogContext, postId, selectedReason!,
                                  _otherController.text.toString());
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                              'Report', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }


  Future<void> callReportPostAPI(BuildContext context, int potID,
      String selectedReason, String message) async {
    String pID = potID.toString();

    LoadingDialog.newDialog(Get.context!);
    var url = Uri.parse(
        '${ApiUrls.chatReportURL}?user_id=${GlobalConstants
            .userId}&reported_to=${widget.randomUserId}&message=$selectedReason');
   // print('chatReportURL URL $url');

    var response = await http.get(url);
   // print("chatReportURL Response : ${response.body}");


    LoadingDialog.closeLoader(Get.context!);
    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        showReportSuccessDialog(Get.context!);
      }
    } else {
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }

  void showReportSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevents closing by tapping outside
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green,
                  radius: 30,
                  child: Icon(Icons.check, color: Colors.white, size: 30),
                ),
                SizedBox(height: 20),
                Text(
                  "Report Successful",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "Thanks for reporting us, it will\nhelp us to keep the openCT\ncommunity safe",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      "OKAY",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAnimatedDeleteDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Delete Chat",
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: _buildDeleteDialog(context),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildDeleteDialog(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 300,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Clear this chat?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 12),
            Text(
              'Are you sure you want to clear this chat?',
              style: TextStyle(fontSize: 14, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    foregroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    callDeleteChatAPI();
                  },
                  child: Text('Delete'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void showSendFriendRequestSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevents closing by tapping outside
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green,
                  radius: 30,
                  child: Icon(Icons.check, color: Colors.white, size: 30),
                ),
                SizedBox(height: 20),
                Text(
                  "Sent Successfully",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "Friend Request sent successfully to ${widget.randomUserName}. Please wait for their approval",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      "OKAY",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Future<void> loadChatsHistory() async {
    var url = Uri.parse(
        '${ApiUrls.randomFriendsChatListURL}?user_id=${GlobalConstants
            .userId}&random_user_id=${widget.randomUserId}');
  //  print('randomFriendsChatListURL URL $url');

    var response = await http.get(url);
   // print("randomFriendsChatListURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['user_chatting_list'];
        if (dataList.isNotEmpty) {
          _messages.clear();
          for (int i = 0; i < dataList.length; i++) {
            Message message = Message(
                id: dataList[i]['id'].toString(),
                text: dataList[i]['Message'].toString(),
                time: dataList[i]['chatting_at'],
                isMe: dataList[i]['sender_id'].toString() == GlobalConstants.userId
                    ? true
                    : false
            );
            _messages.add(message);

          }
          // _messages = _messages.reversed.toList();
        }
      }
      setState(() {
        dataLoaded = true;
      });
    }
  }



  Future<void> callSendChatAPI() async {
    var url = Uri.parse(
        '${ApiUrls.randomFriendsSendChatURL}?user_id=${GlobalConstants
            .userId}&random_user_id=${widget.randomUserId}&message=${_controller.text.trim()}');
   // print('randomFriendsSendChatURL URL $url');

    var response = await http.get(url);
  //  print("randomFriendsSendChatURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        _controller.clear();
        loadChatsHistory();
      }

    }
  }



  Future<void> sendFriendRequest() async {
    LoadingDialog.newDialog(context);
    var url = Uri.parse(
        '${ApiUrls.sendFriendRequestURL}?user_id=${GlobalConstants
            .userId}&random_user_id=${widget.randomUserId}');
   // print('sendFriendRequestURL URL $url');

    var response = await http.get(url);
   // print("sendFriendRequestURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      LoadingDialog.closeLoader(context);
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        setState(() {
          isFriendRequestSent = true;
        });
        showSendFriendRequestSuccessDialog(context);
      }

    }
  }

  openBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Wrap(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: (){
                        Get.back();
                        Get.to(ChatWithBodyScreen());
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.all(8.0),
                        margin: EdgeInsets.all(8),
                        decoration:  BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                                bottomLeft: Radius.circular(10),
                                bottomRight: Radius.circular(10)),
                            color: appColor),
                        child: const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.person_add, color: Colors.white, size: 26,),
                              SizedBox(width: 10,),
                              Text(
                                'New Friend',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              
                    GestureDetector(
                      onTap: (){
                        Get.offAll(() => const Dashboard());
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.all(8.0),
                        margin: EdgeInsets.all(8),
                        decoration:  BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                                bottomLeft: Radius.circular(10),
                                bottomRight: Radius.circular(10)),
                            color: Colors.red),
                        child: const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(CupertinoIcons.clear_circled, color: Colors.white, size: 26,),
                              SizedBox(width: 10,),
                              Text(
                                'Close Chat',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showDeleteOptions(BuildContext context, String messageId, bool isOwnMessage) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red,),
                title: const Text('Delete for Me', style: TextStyle(color: Colors.red),),
                onTap: () {
                  Navigator.pop(context);
                  deleteForMe(messageId);
                },
              ),
              isOwnMessage ? ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red,),
                title: const Text('Delete for Everyone', style: TextStyle(color: Colors.red),),
                onTap: () {
                  Navigator.pop(context);
                  deleteForEveryone(messageId);
                },
              ) : SizedBox(),
            ],
          ),
        );
      },
    );
  }

  Future<void> deleteForEveryone(String messageId) async {
    var url = Uri.parse(ApiUrls.deleteChatMessageURL);
   // print('deleteForEveryoneURL URL $url');

    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'message_id': messageId,
        'user_id': GlobalConstants.userId,
        'type': 'everyone'
      },
    );
   // print("deleteForEveryoneURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        setState(() {
          loadChatsHistory();
        });

        // Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    }
  }

  Future<void> deleteForMe(String messageId) async {
    var url = Uri.parse(ApiUrls.deleteChatMessageURL);
   // print('deleteForMeURL URL $url');

    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'message_id': messageId,
        'user_id': GlobalConstants.userId,
        'type': 'me'
      },
    );
   // print("deleteForMeURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        setState(() {
          loadChatsHistory();
        });

        // Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    }
  }

  Future<void> callDeleteChatAPI() async {
    var url = Uri.parse('${ApiUrls.clearChatFriendRandomURL}?user_id=${GlobalConstants.userId}&friend_id=${widget.randomUserId}');
   // print('clearChatURL URL $url');

    var response = await http.get(
      url,
    );
    print("clearChatURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        Get.snackbar(
            "Chat Cleared",
            'Chat Cleared Successfully.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white
        );
        setState(() {
          _messages.clear();
        });

        // Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
        // Navigator.of(context).pop();
      }
    }
  }
}
/*

*/
