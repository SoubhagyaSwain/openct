import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/app_colors.dart';
import 'dart:convert';

import '../utils/api_urls.dart';
import '../utils/global_constants.dart';
import '../utils/loading_dialog.dart';

class CommentScreen extends StatefulWidget {
  final String postId;
  final String postUserId;
  const CommentScreen({super.key,  required this.postId,  required this.postUserId});

  @override
  State<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<CommentScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Comment> comments = [];
  bool isLoading = true;
  bool _shouldScroll = false;

  @override
  void initState() {
    super.initState();
    fetchComments();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchComments() async {
    setState(() => isLoading = true);

    final url = Uri.parse("${ApiUrls.commentsListSpiritURL}?post_id=${widget.postId}");
   // print("fetchComments URL: $url");
    final response = await http.get(url);
    //print("fetchComments RESPONSE: ${response.body}");
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["status"] == "1" && data["comment_list"] is List) {
        comments = (data["comment_list"] as List)
            .map((e) => Comment.fromJson(e))
            .toList();
      } else {
        comments = [];
      }
    } else {
      comments = [];
    }

    setState(() => isLoading = false);

    if (_shouldScroll) {
      scrollToBottom();
      _shouldScroll = false;
    }
  }

  Future<void> postComment(String text) async {
    if (text.trim().isEmpty) return;

    var url = Uri.parse('${ApiUrls.postCommentSpiritURL}?post_id=${widget.postId}&user_id=${GlobalConstants.userId}&comment=$text');
   // print('Comment Spirit URL $url');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      _controller.clear();
      _shouldScroll = true;
      fetchComments();
    }
  }

  void scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  String _sanitizeAvatar(String url) {
    return url.replaceAll("https://openct.co/admin/", "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Comments")),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : comments.isEmpty
                ? const Center(child: Text("No comments yet", style: TextStyle(fontSize: 16)))
                : ListView.builder(
              controller: _scrollController,
              itemCount: comments.length,
                itemBuilder: (context, index) {
                  final comment = comments[index];
                  return GestureDetector(
                    onLongPress: (){
                      if(widget.postUserId==GlobalConstants.userId || comment.userId == GlobalConstants.userId){
                        showDeleteOptions(context,comment);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start, // Align avatar to top
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: CachedNetworkImageProvider(
                              _sanitizeAvatar(comment.avatar),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comment.userName,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  comment.comment,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  comment.commentAt,
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

            ),
          ),
          const Divider(height: 1),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                 /* const CircleAvatar(
                    radius: 16,
                    backgroundImage: NetworkImage("https://i.pravatar.cc/300"), // Replace with actual user avatar
                  ),*/
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Add a comment...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => postComment(_controller.text),
                    child:  Text("Post", style: TextStyle(
                      color: appColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16
                    ),),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }



  void showDeleteOptions(BuildContext context, Comment comment) {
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
                title: const Text('Delete Comment', style: TextStyle(color: Colors.red),),
                onTap: () {
                  Navigator.pop(context);
                  callDeleteCommentAPI(comment);
                 // deleteForMe(messageId);
                },
              ),
              /*ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red,),
                title: const Text('Delete for Everyone', style: TextStyle(color: Colors.red),),
                onTap: () {
                  Navigator.pop(context);
                 // deleteForEveryone(messageId);
                },
              ),*/
            ],
          ),
        );
      },
    );
  }



  Future<void> callDeleteCommentAPI(Comment comment) async {


    LoadingDialog.newDialog(context);
    var url = Uri.parse(
        '${ApiUrls.deleteCommentSpiritURL}?post_id=${widget.postId}&user_id=${GlobalConstants.userId}&comment_id=${comment.commentId}');
    // print('deleteCommentSpiritURL URL $url');

    var response = await http.get(url);
    // print("deleteCommentSpiritURL Response : ${response.body}");

    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        fetchComments();
        Get.snackbar("DELETED!!", 'Comment deleted successfully.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } else {
      Get.snackbar("ERROR!!", 'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }
}


class Comment {
  final String commentId;
  final String userId;
  final String userName;
  final String postId;
  final String avatar;
  final String comment;
  final String commentAt;

  Comment({
    required this.commentId,
    required this.userId,
    required this.userName,
    required this.postId,
    required this.avatar,
    required this.comment,
    required this.commentAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      commentId: json["comment_id"].toString(),
      userId: json["user_id"].toString(),
      userName: json["user_name"],
      postId: json["post_id"].toString(),
      avatar: json["avatar"],
      comment: json["comment"],
      commentAt: json["comment_at"],
    );
  }
}
