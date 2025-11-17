import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/models/spirit_category.dart';
import 'package:openct/spirit/comment_screen.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../models/spirit_post.dart';
import '../notification/show_notification.dart';
import '../profile/web_views.dart';
import '../utils/api_urls.dart';
import '../utils/global_constants.dart';
import '../utils/loading_dialog.dart';
import '../utils/shared_prefs.dart';
import 'create_spirit.dart';
import 'full_screen_image.dart';

class SpiritScreen extends StatefulWidget {
  const SpiritScreen({super.key});

  @override
  State<SpiritScreen> createState() => _SpiritScreenState();
}

class _SpiritScreenState extends State<SpiritScreen> {
  bool isCategoryLoading = true;
  bool isPostLoading = true;

  //CATEGORY
  List<CategoryModel> categories = [];
  List<PostModel> posts = [];
  List<PostModel> tempPosts = [];

  @override
  void initState() {
    super.initState();
    loadCategories();
    loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(),
      body: Column(
        children: [
          SizedBox(
            height: 5,
          ),
          buildCategoryList(),
          Expanded(
            child: isPostLoading ? buildShimmerList() : buildPostList(),
          ),
        ],
      ),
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
    if (posts.isNotEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          // return PostCard(post: posts[index],onLike: () => handleLike(index),);
          return postCard(context, posts[index], index);
        },
      );
    } else {
      return Center(
          child: Text("No Posts Found", style: TextStyle(fontSize: 16)));
    }
  }

  void handleLike(int index) async {
    //   print('handleLike 1');
    PostModel post = posts[index];

    // Backup original state
    String oldLiked = post.like_status;
    int oldLikeCount = post.likes_count;

    // Optimistically update UI
    setState(() {
      post.like_status = post.like_status == '0' ? "1" : "0";
      // post.likes_count += post.isLiked ? 1 : -1;
      if (post.like_status == '0') {
        post.likes_count = post.likes_count - 1;
      } else {
        post.likes_count = post.likes_count + 1;
      }
    });
    // print('handleLike 2');
    var url = Uri.parse(
        '${ApiUrls.likeSpiritURL}?user_id=${GlobalConstants.userId}&post_id=${post.post_id}');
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

  AppBar buildAppBar() {
    return AppBar(
      title: const Text('Hive', style: TextStyle(color: Colors.blue)),
      backgroundColor: Colors.white,
      elevation: 1,
      actions: [
        IconButton(
            icon: const Icon(Icons.add_box_outlined, color: Colors.blue),
            onPressed: () async {
              // Get.to(() => CreatePostScreen(categories : categories));
              final result =
                  await Get.to(() => CreatePostScreen(categories: categories));
              if (result == true) {
                loadPosts(); // ⬅️ reload posts if new post was created
                Get.snackbar(
                  "Success",
                  "Hive posted successfully!",
                  backgroundColor: appColor,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.TOP,
                  margin: EdgeInsets.all(10),
                  borderRadius: 10,
                );
              }
            }),
        IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.blue),
            onPressed: () {
              Get.to(ShowNotification());
            }),
      ],
    );
  }

  Widget buildCategoryList() {
    if (isCategoryLoading) {
      return buildCategoryShimmer();
    }
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return buildCategoryItem(cat.id, cat.logoUrl, cat.name);
        },
      ),
    );
  }

  Widget buildCategoryShimmer() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5, // number of shimmer items
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.white,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.grey.shade400,
                ),
                const SizedBox(height: 5),
                Container(
                  width: 40,
                  height: 10,
                  color: Colors.grey.shade400,
                ),
              ],
            ).paddingSymmetric(horizontal: 8),
          );
        },
      ),
    );
  }

  Widget buildCategoryItem(String id, iconUrl, label) {
    return GestureDetector(
      onTap: () {
        callFilterSpiritsAPI(id);
      },
      child: Column(
        children: [
          CircleAvatar(
              radius: 25,
              backgroundColor: Colors.blue.shade50,
              backgroundImage:
                  NetworkImage(iconUrl) // Or NetworkImage if from server
              ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ).paddingSymmetric(horizontal: 8),
    );
  }

  Future<void> loadCategories() async {
    var url = Uri.parse(ApiUrls.spiritCategoryURL);
    //print('BANNERS URL $url');

    var response = await http.get(url);
    // print("SPIRIT CATEGORY RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['user_category'];
        if (dataList.isNotEmpty) {
          categories =
              dataList.map((data) => CategoryModel.fromJson(data)).toList();
        }
      }
      setState(() {
        isCategoryLoading = false;
      });
    }
  }

  Future<void> loadPosts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(SharedPrefs.userId);
    var url = Uri.parse('${ApiUrls.spiritPostsURL}?user_id=${id!}');
    // print('SPIRIT POST URL $url');

    var response = await http.get(url);
    // print("SPIRIT POST RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['spirit_list'];
        if (dataList.isNotEmpty) {
          posts = dataList.map((data) => PostModel.fromJson(data)).toList();
          tempPosts = dataList.map((data) => PostModel.fromJson(data)).toList();
        }
      }

      setState(() {
        isPostLoading = false;
      });
    }
  }

  Widget postCard(BuildContext context, PostModel post, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundImage:
                NetworkImage(post.avatar), // Replace with your profile pic
          ),
          title: Text(
            post.user_name,
            style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.normal),
          ),
          subtitle: Text(
            post.posted_at,
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),

          //trailing: const Icon(Icons.more_vert),
          trailing: PopupMenuButton<String>(
            padding: const EdgeInsets.only(left: 25),
            onSelected: (value) {
              if (value == 'Help') {
                Get.to(() =>
                    AppWebViews(url: ApiUrls.aboutUs, title: 'Help & Support'));
              } else if (value == 'Report') {
                showReportDialog(context, post.post_id);
              } else if (value == 'Block User') {
                // Handle Report action
                blockUser(post.posted_userid);
              } else if (value == 'Delete Post') {
                // Handle Report action

                deletePost(post.post_id, post.posted_userid, context);
              }
            },
            icon: Icon(Icons.more_vert),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'Help',
                child: Text('Help'),
              ),
              /*PopupMenuItem<String>(
                value: 'Report',
                child: Text('Report'),
              ),*/

              if (post.posted_userid == GlobalConstants.userId) ...[
                PopupMenuItem<String>(
                  value: 'Delete Post',
                  child: Text('Delete Post'),
                ),
              ] else ...[
                PopupMenuItem<String>(
                  value: 'Report',
                  child: Text('Report'),
                ),
                PopupMenuItem<String>(
                  value: 'Block User',
                  child: Text('Block User'),
                ),
              ]
            ],
          ),
        ),
       /* Padding(
          padding: const EdgeInsets.fromLTRB(70, 0, 16, 0),
          child: Text(
            post.post,
            style: const TextStyle(fontSize: 15, color: Colors.black),
          ),
        ),*/

        Padding(
          padding: const EdgeInsets.fromLTRB(70, 0, 16, 0),
          child: InlineExpandableText(
            text: post.post,
            trimLines: 3, // show 3 lines max, then inline "See more"
          ),
        ),



        const SizedBox(height: 10),
        post.post_image == '0'
            ? SizedBox()
            : /*GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FullScreenImageView(imageUrl: post.post_image),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(70, 0, 22, 0),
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
              )*/
            Padding(
                padding: const EdgeInsets.fromLTRB(70, 0, 22, 0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) =>
                            FullScreenImageView(imageUrl: post.post_image),
                        transitionsBuilder: (_, animation, __, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                      ),
                    );
                  },
                  child: Hero(
                    tag: post.post_image,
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
                ),
              ),
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Spacer(),
              GestureDetector(
                  onTap: () {
                    handleLike(index);
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      // background color
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20)),
                      // makes it a circle
                      border: Border.all(
                        color: appColor, // border color
                        width: 0.5, // border width
                      ),
                    ),
                    child: LikeReactionButton(
                      icon: post.like_status == '1'
                          ? Icons.favorite
                          : Icons.favorite_border,
                      count: post.likes_count,
                      selectedColor:
                          post.like_status == '1' ? Colors.red : Colors.black26,
                    ),
                  )),
              SizedBox(
                width: 10,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CommentScreen(postId: post.post_id.toString(), postUserId: post.posted_userid.toString(),),
                    ),
                  ).then(
                    (value) => loadPosts(),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 2, 10, 2),
                  decoration: BoxDecoration(
                    color: Colors.white, // background color
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20)), // makes it a circle
                    border: Border.all(
                      color: appColor, // border color
                      width: 0.5, // border width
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
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                      ...reportOptions.map((option) => RadioListTile<String>(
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
                                  dialogContext,
                                  postId,
                                  selectedReason!,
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
                          child: Text('Report',
                              style: TextStyle(color: Colors.white)),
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

  Future<void> deletePost(
      int post_id, String posted_userid, BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('DELETE!!'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('NO')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('YES')),
        ],
      ),
    );
    if (confirm != true) return;
    callDeleteSpiritAPI(post_id, posted_userid, context);
  }

  Future<void> blockUser(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: const Text('Are you sure you want to block this user?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('NO')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('YES')),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      String url =
          '${ApiUrls.unblockUserURL}?user_id=${GlobalConstants.userId}&blocked_user_id=$userId';
      debugPrint('Blocking user URL: $url');
      final response = await http.get(Uri.parse(url));
      debugPrint('Blocking user Response: ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == '1') {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('User Blocked')));
          loadPosts();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data['message'] ?? 'Block failed')));
        }
      }
    } catch (e) {
      debugPrint('Error unblocking user: $e');
    }
  }

  Future<void> callReportPostAPI(BuildContext context, int potID,
      String selectedReason, String message) async {
    String pID = potID.toString();

    LoadingDialog.newDialog(Get.context!);
    var url = Uri.parse(
        '${ApiUrls.reportSpiritPostURL}?user_id=${GlobalConstants.userId}&post_id=$pID&report_type=$selectedReason&message=$message');
    // print('Report Spirit URL $url');

    var response = await http.get(url);
    // print("Report Spirit Response : ${response.body}");

    LoadingDialog.closeLoader(Get.context!);
    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        showReportSuccessDialog(Get.context!);
      }
    } else {
      Get.snackbar("ERROR!!", 'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  void showReportSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevents closing by tapping outside
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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

  Future<void> callFilterSpiritsAPI(String id) async {
    posts.clear();
    for (int i = 0; i < tempPosts.length; i++) {
      if (tempPosts[i].cat_id.toString() == id) {
        posts.add(tempPosts[i]);
      }
    }
    setState(() {});
  }

  Future<void> callDeleteSpiritAPI(
      int post_id, String posted_userid, BuildContext context) async {
    // LoadingDialog.newDialog(context);
    var url = Uri.parse(
        '${ApiUrls.deleteSpiritURL}?user_id=$posted_userid&post_id=$post_id');
    // print('DELETE SPIRIT URL $url');

    var response = await http.get(url);
    // print("DELETE SPIRIT RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      //LoadingDialog.closeLoader(context);
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        Get.snackbar("DELETED!!", 'POST DELETED SUCCESSFULLY!!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        loadPosts();
      }
    }
  }
}

class CategoryItem extends StatelessWidget {
  final String id;
  final String iconUrl;
  final String label;

  const CategoryItem(
      {required this.id,
      required this.iconUrl,
      required this.label,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
            radius: 25,
            backgroundColor: Colors.blue.shade50,
            backgroundImage:
                NetworkImage(iconUrl) // Or NetworkImage if from server
            ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ).paddingSymmetric(horizontal: 8);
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
        Icon(
          icon,
          color: count > 0 ? Colors.red : Colors.black26,
          size: 18,
        ),
        const SizedBox(width: 4),
        Text('' + count.toString()),
      ],
    );
  }
}

class LikeReactionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color selectedColor;

  const LikeReactionButton(
      {required this.icon,
      required this.count,
      required this.selectedColor,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: selectedColor,
          size: 20,
        ),
        const SizedBox(width: 4),
        Text('' + count.toString()),
      ],
    );
  }
}




class InlineExpandableText extends StatefulWidget {
  final String text;
  final int trimLines;

  const InlineExpandableText({
    Key? key,
    required this.text,
    this.trimLines = 3,
  }) : super(key: key);

  @override
  State<InlineExpandableText> createState() => _InlineExpandableTextState();
}

class _InlineExpandableTextState extends State<InlineExpandableText> {
  bool _expanded = false;
  bool _isOverflow = false;
  String? _truncatedText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculateText());
  }

  void _calculateText() {
    final textSpan = TextSpan(
      text: widget.text,
      style: const TextStyle(fontSize: 15, color: Colors.black),
    );

    final tp = TextPainter(
      text: textSpan,
      maxLines: widget.trimLines,
      textDirection: TextDirection.ltr,
    );

    tp.layout(maxWidth: MediaQuery.of(context).size.width - 70 - 16);

    if (tp.didExceedMaxLines) {
      setState(() {
        _isOverflow = true;
        _truncatedText = _getTrimmedText(widget.text, tp);
      });
    }
  }

  /// Trims the text visually so only trimLines are visible.
  String _getTrimmedText(String text, TextPainter tp) {
    int min = 0;
    int max = text.length;
    int mid = 0;

    // Binary search to find visible substring that fits in trimLines
    while (min < max) {
      mid = (min + max) ~/ 2;
      final newTp = TextPainter(
        text: TextSpan(
          text: text.substring(0, mid) + '...',
          style: const TextStyle(fontSize: 15),
        ),
        maxLines: widget.trimLines,
        textDirection: TextDirection.ltr,
      );
      newTp.layout(maxWidth: tp.width);

      if (newTp.didExceedMaxLines) {
        max = mid - 1;
      } else {
        min = mid + 1;
      }
    }

    return text.substring(0, max).trim();
  }

  @override
  Widget build(BuildContext context) {
    final displayText =
    (!_isOverflow || _expanded) ? widget.text : '$_truncatedText...';

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 15, color: Colors.black),
        children: [
          TextSpan(text: displayText),
          if (_isOverflow)
            TextSpan(
              text: _expanded ? ' See less' : ' See more',
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => setState(() => _expanded = !_expanded),
            ),
        ],
      ),
    );
  }
}


