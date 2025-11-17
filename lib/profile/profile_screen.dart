import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/profile/edit_profile.dart';
import 'package:openct/profile/settings_home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../models/own_spirit_model.dart';
import '../models/spirit_post.dart';
import '../notification/show_notification.dart';
import '../spirit/comment_screen.dart';
import '../utils/api_urls.dart';
import '../utils/app_colors.dart';
import '../utils/global_constants.dart';
import '../utils/loading_dialog.dart';
import '../utils/shared_prefs.dart';
import 'package:http/http.dart' as http;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  bool dataLoaded  = false;
  List<OwnPostModel> posts  = [];
  String spiritCount = '';
  String likesCount = '';
  String userAvatar = '';

  @override
  void initState() {
    super.initState();
    loadUserDetails();

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: dataLoaded ? SafeArea(
        child: Column(
          children: [
            // Top Row with username, add, and notification
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text(
                    GlobalConstants.userName,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      /*IconButton(icon: const Icon(Icons.add_box_outlined, color: Colors.blue), onPressed: () async{

                      }),*/
                      IconButton(icon: const Icon(Icons.notifications_none, color: Colors.blue), onPressed: () {
                        Get.to(ShowNotification());
                      }),
                    ],
                  ),
                ],
              ),
            ),




            const SizedBox(height: 12),

            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children:  [
                SizedBox(width: 50),
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(userAvatar), // Replace with your asset
                ),

                Spacer(),
                Column(
                  children: [
                    Text(
                      spiritCount,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text('hives'),
                  ],
                ),
                SizedBox(width: 40),
                Column(
                  children: [
                    Text(
                      likesCount,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text('likes'),
                  ],
                ),
                SizedBox(width: 60),
              ],
            ),

            const SizedBox(height: 30),

            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: (){
                        Get.to(EditProfile());
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 1,vertical: 11),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: const Text(
                            'Edit Profile',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white),
                      onPressed: () {
                        Get.to(SettingsHome());
                      },
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            Divider(
              color: backgroundColor,
              thickness: 5,
            ),
            const SizedBox(height: 1),
            Expanded(
              child: dataLoaded ?   buildPostList() : buildShimmerList(),
            ),
          ],
        ),
      ) : Center(child: CircularProgressIndicator()),
    );
  }

  Widget buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: 5,
      itemBuilder: (context, index) {
        return const ShimmerPostCard();
      },
    );

  }

  Widget buildPostList() {
    if(posts.isNotEmpty){
      return ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          return postCard( posts[index], context);
        },
      );
    }
    else{
    return Center(child: Text('No Posts'));
    }
  }

  Future<void> loadPosts() async{
    posts.clear();
    var url = Uri.parse('${ApiUrls.userSpiritListURL}?user_id=${GlobalConstants.userId}');
   // var url = Uri.parse('${ApiUrls.userSpiritListURL}?user_id=159');
   // print('userSPIRIT POST URL $url');

    var response = await http.get(url);
  //  print("userSPIRIT POST RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['spirit_list'];
        if (dataList.isNotEmpty){
          posts = dataList.map((data) => OwnPostModel.fromJson(data)).toList();
          /*tempPost = dataList.map((data) => PostModel.fromJson(data)).toList();
          for(int i =0 ; i<tempPost.length; i++){
            if(tempPost[i].posted_userid == GlobalConstants.userId){
              posts.add(tempPost[i]);
            }
          }*/

        }

      }

      setState(() {
        dataLoaded = true;
      });


    }

  }

  Future<void> loadUserDetails() async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(SharedPrefs.userId);
    var url = Uri.parse('${ApiUrls.userProfileURL}?user_id=${id!}');
   // print('USER PROFILE URL $url');

    var response = await http.get(url);
  //  print("USER PROFILE RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        spiritCount = map['user_profile']['spirits'].toString();
        likesCount = map['user_profile']['likes'].toString();
        userAvatar = map['user_profile']['avatar'].toString();

      }

      loadPosts();


    }

  }


  Widget postCard(OwnPostModel post, BuildContext context){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading:  CircleAvatar(
            backgroundImage: NetworkImage(post.avatar), // Replace with your profile pic
          ),
          title: Text(post.user_name, style:  TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.normal),),
          subtitle: Text(post.posted_at, style: TextStyle(fontSize: 13,color: Colors.black54),),

          trailing: IconButton(icon: const Icon(CupertinoIcons.delete), onPressed: (){


            showDialog(
              context: context,
              barrierDismissible: true, // Prevents closing by tapping outside
              builder: (context) {
                return Dialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.red,
                          radius: 30,
                          child: Icon(Icons.delete, color: Colors.white, size: 30),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "DELETE",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Are You Sure You Want to Delete this Post?",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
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
                                callDeleteSpiritAPI(post.post_id, GlobalConstants.userId, context);
                                // _deleteChat();
                              },
                              child: Text('Delete'),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            );


          },),
        ),



        Padding(
          padding: const EdgeInsets.fromLTRB(70,0,16,0),
          child: Text(
            post.post,
            style: const TextStyle(fontSize: 14, color: Colors.black),
          ),
        ),
        const SizedBox(height: 10),
        post.post_image == '0'
            ? SizedBox()
            : Padding(
          padding: const EdgeInsets.fromLTRB(70,0,22,0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              post.post_image,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
            ),
          ),
        ),
        const SizedBox(height: 10),
        /*Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ReactionButton(icon: post.like_status == '1'
                    ? Icons.favorite
                    : Icons.favorite_border, count: post.likes_count),
                ReactionButton(icon: CupertinoIcons.chat_bubble, count: post.comment_count),
                const Icon(Icons.share),
              ],
            ),
          ),*/
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Spacer(),
              GestureDetector(
                  onTap : (){
                    handleLike(post);
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10,2,10,2),
                    decoration: BoxDecoration(
                      color: Colors.white, // background color
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20)), // makes it a circle
                      border: Border.all(
                        color: appColor, // border color
                        width: 0.5,         // border width
                      ),
                    ),
                    child: LikeReactionButton(
                      icon: post.like_status == '1'
                          ? Icons.favorite
                          : Icons.favorite_border,
                      count: post.likes_count,
                      selectedColor: post.like_status == '1'
                          ? Colors.red : Colors.black26,
                    ),
                  )),
              SizedBox(width: 10,),
              GestureDetector(
                onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CommentScreen(
                          postId: post.post_id.toString(),
                        postUserId: GlobalConstants.userId,
                      ),
                    ),
                  ).then(
                        (value) => loadPosts(),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10,2,10,2),
                  decoration: BoxDecoration(
                    color: Colors.white, // background color
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20)), // makes it a circle
                    border: Border.all(
                      color: appColor, // border color
                      width: 0.5,         // border width
                    ),
                  ),
                  child: ReactionButton(
                      icon: CupertinoIcons.chat_bubble,
                      count: post.comment_count),
                ),
              ),

            ],
          ),
        ),
        const SizedBox(height: 10),
        const Divider(),
      ],
    );
  }

  Future<void> callDeleteSpiritAPI(int post_id, String posted_userid, BuildContext context) async{
   // LoadingDialog.newDialog(context);
    var url = Uri.parse('${ApiUrls.deleteSpiritURL}?user_id=$posted_userid&post_id=$post_id');
   // print('DELETE SPIRIT URL $url');

    var response = await http.get(url);
   // print("DELETE SPIRIT RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      //LoadingDialog.closeLoader(context);
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        loadPosts();
      }




    }
  }

  void handleLike(OwnPostModel post) async {
  //  print('handleLike 1');
   // OwnPostModel post = posts[index];

    // Backup original state
    String oldLiked = post.like_status;
    int oldLikeCount = post.likes_count;

    // Optimistically update UI
    setState(() {
      post.like_status = post.like_status == '0' ? "1" : "0";
      // post.likes_count += post.isLiked ? 1 : -1;
      if(post.like_status == '0'){
        post.likes_count = post.likes_count - 1;
      }else{
        post.likes_count = post.likes_count + 1;
      }
    });
   // print('handleLike 2');
    var url = Uri.parse('${ApiUrls.likeSpiritURL}?user_id=${GlobalConstants.userId}&post_id=${post.post_id}');
   // print('Like Spirit URL $url');

    var response = await http.get(url);
   // print("Like Spirit Response : ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] != '1') {
        // API failed — revert
        setState(() {
          post.like_status = oldLiked;
          post.likes_count = oldLikeCount;
          loadPosts();
        });
        Get.snackbar("Error", "Failed to like post");
      }
    }


  }
}

class ShimmerPostCard extends StatelessWidget {
  const ShimmerPostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.white,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          height: 300,
          width: double.infinity,
          color: Colors.grey,
        ),
      ),
    );
  }
}







class ReactionButton extends StatelessWidget {
  final IconData icon;
  final int count;

  const ReactionButton({required this.icon, required this.count, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.red),
        const SizedBox(width: 4),
        Text(''+count.toString()),
      ],
    );
  }
}

class LikeReactionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color selectedColor;

  const LikeReactionButton(
      {required this.icon, required this.count, required this.selectedColor, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: selectedColor, size: 20,),
        const SizedBox(width: 4),
        Text('' + count.toString()),
      ],
    );
  }
}