import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/chats/group_details.dart';
import '../../utils/api_urls.dart';
import '../../utils/global_constants.dart';
import '../../utils/loading_dialog.dart';
import '../profile/web_views.dart';


class Message {
  final String text;
  final String time;
  final bool isMe;

  Message({required this.text, required this.time, required this.isMe});
}
class GroupChatDetails extends StatefulWidget {
  final String name,id;
  const GroupChatDetails({super.key, required this.name, required this.id});

  @override
  State<GroupChatDetails> createState() => _GroupChatDetailsState();
}

class _GroupChatDetailsState extends State<GroupChatDetails> {
  bool dataLoaded = false;
  bool firstTime = true;
  Timer? _timer;

   List<Map<String, dynamic>> messages = [];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadChatsHistory();
    _timer = Timer.periodic(Duration(seconds: 5), (timer) {
      loadChatsHistory(); // fetch every 5 seconds
    });

  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    callSendChatAPI();


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(),
        title: GestureDetector(
          onTap: (){
            Get.to(GroupDetails(groupId: widget.id, groupName: widget.name,));
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: AssetImage('assets/images/group_icon.png'), // Replace with real asset
                radius: 16,
              ),
              SizedBox(width: 8),
              Expanded(child: Text(widget.name, overflow: TextOverflow.ellipsis, maxLines: 1,)),
            ],
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'Help') {
                Get.to(()=>AppWebViews(
                    url:ApiUrls.aboutUs,
                    title:'Help & Support'
                ));
              } else if (value == 'Report') {
               // showReportDialog(context, 3);
              } else if (value == 'Leave Group') {
                
              }else if (value == 'Clear Chat') {
                _showAnimatedDeleteDialog(context);
              }
              
            },
            itemBuilder: (BuildContext context) {
              return {'Help', 'Clear Chat', /*'Leave Group'*/}.map((String choice) {
                return PopupMenuItem<String>(
                  value: choice,
                  child: Text(choice),
                );
              }).toList();
            },
          ),

        ],
      ),
      body: dataLoaded ? Column(
        children: [
          Expanded(
            child: messages.isNotEmpty ? ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                bool isOwnMessage = msg['isMe'];
                return GestureDetector(
                  onLongPress: (){
                    /*if(isOwnMessage){
                      showDeleteOptions(context, msg['id']);
                    }*/
                    showDeleteOptions(context, msg['id'], isOwnMessage);
                  },
                  child: MessageBubble(
                    message: msg['message'],
                    time: msg['time'],
                    isMe: msg['isMe'],
                    sender: msg['sender'],
                    avatar: msg['avatar'],
                  ),
                );
              },
            ) : const Center(child: Text('Start chatting...')),
          ),
          SafeArea(
            child: ChatInputField(
              controller: _textController,
              onSend: _sendMessage,
            ),
          ),
        ],
      ) : Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> callSendChatAPI() async {
    var url = Uri.parse(
        '${ApiUrls.groupSendChatURL}?user_id=${GlobalConstants
            .userId}&group_id=${widget.id}&message=${_textController.text.trim()}');
   // print('groupSendChatURL URL $url');

    var response = await http.get(url);
   // print("groupSendChatURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
       // FocusScope.of(context).unfocus();
        setState(() {
          loadChatsHistory();
        });

        _textController.clear();
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }

    }
  }

  Future<void> loadChatsHistory() async {
    var url = Uri.parse(
        '${ApiUrls.groupChatsListURL}?user_id=${GlobalConstants
            .userId}&group_id=${widget.id}');
   // print('groupChatsListURL URL $url');

    var response = await http.get(url);
   // print("groupChatsListURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> data = map['user_message'];

        if (data.isNotEmpty) {
          messages.clear();
          List<Map<String, dynamic>> loadedChats = data.map<Map<String, dynamic>>((chat) {
            return {
              "message": chat['message'] ?? '',
              "group_id": chat['group_id'] ?? '',
              "id": chat['id'].toString() ?? '',
              "time": chat['chatting_at'] ?? '',
              "user_id": chat['user_id'],
              "isMe": chat['user_id']==GlobalConstants.userId ? true : false,
              'sender': chat['user_name'],
              'avatar': chat['avatar'],
            };
          }).toList();

          messages.addAll(loadedChats);
          messages = messages.reversed.toList();
        }

        if(true){
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        }


      }
      setState(() {
        dataLoaded = true;
        firstTime = false;
      });
    }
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
    var url = Uri.parse(ApiUrls.deleteForEveryoneURL);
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
   //  print("deleteForEveryoneURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        setState(() {
          loadChatsHistory();
        });

        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    }
  }

  Future<void> deleteForMe(String messageId) async {
    var url = Uri.parse(ApiUrls.deleteForMeURL);
    //print('deleteForMeURL URL $url');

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

        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    }
  }

  void _showAnimatedDeleteDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Clear Chat",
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



  Future<void> callDeleteChatAPI() async {
    var url = Uri.parse(ApiUrls.clearChatURL);
   // print('clearChatURL URL $url');

    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'group_id': widget.id,
        'user_id': GlobalConstants.userId,
      },
    );
   // print("clearChatURL RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        Get.snackbar(
            "Chat Cleared",
            'Group Chat Cleared Successfully.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white
        );
        setState(() {
          loadChatsHistory();
        });

        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
        Navigator.of(context).pop();
      }
    }
  }

}

class ChatInputField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey, width: 0.2)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Type a message...",
                hintStyle: const TextStyle(color: Colors.grey),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: const Color(0xFFF1F1F1),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFF3E7BFA),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: onSend,
            ),
          )
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final String message;
  final String time;
  final bool isMe;
  final String? sender;
  final String? avatar;

  const MessageBubble({
    super.key,
    required this.message,
    required this.time,
    required this.isMe,
    this.sender,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isMe ? const Color(0xFF3E7BFA) : const Color(0xFFF3F3F3);
    final textColor = isMe ? Colors.white : Colors.black87;
    final alignment = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe && avatar != null)
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(avatar!),
            ),
          if (!isMe) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: alignment,
                children: [
                  if (!isMe && sender != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        sender!,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Text(
                    message,
                    style: TextStyle(fontSize: 14, color: textColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,textAlign: TextAlign.start,
                    style: TextStyle(fontSize: 11, color: textColor.withOpacity(0.7,)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


}