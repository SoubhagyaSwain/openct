import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/home/events/events_home.dart';
import 'package:openct/home/mind_space/mind_space_home.dart';
import 'package:openct/home/talk_with_experts/talk_with_experts_home.dart';
import 'package:openct/home/tips/tips_home.dart';
import 'package:openct/notification/show_notification.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import '../models/category.dart';
import '../profile/web_views.dart';
import '../test.dart';
import '../utils/api_urls.dart';
import 'chat_with_body/chat_with_body_screen.dart';
import 'music/music_home.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  bool dataLoaded = false;
  String? topImageUrl;

  CarouselSliderController carouselController = CarouselSliderController();
  List<String> bannerImages = [];
  List<String> bannerLinks = [];
  int currentIndex = 0;

  //CATEGORY
  List<Category> categories = [];

  //BOTTOM BANNER
  List<String> bottomBannerImages = [];
  CarouselSliderController carouselControllerBottom = CarouselSliderController();
  int currentIndexBottom = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callTopImageApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: dataLoaded ? SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 10,),
            /*topImage(context),
            SizedBox(height: 10,),*/
            banner(),
            SizedBox(height: 5,),
            strangerUI(context),
            SizedBox(height: 1,),
            /*expertsUI(context),
            SizedBox(height: 1,),*/
            eventsUI(context),
            SizedBox(height: 1,),
            categoryUI(context),
            SizedBox(height: 1,),
            bottomBanner(),
          ],
        ),
      ) : Center(
            child: preLoader(context),
          )),
    );
  }


  Widget preLoader(BuildContext context){
    return Container(
      height: MediaQuery.of(context).size.height / 4.5,
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 5),
      decoration: const BoxDecoration(
        borderRadius:  BorderRadius.all(Radius.circular(10)),
        color: Colors.white,
      ),

      child: Column(
        children: [
          SizedBox(height: 10,),
          Center(
            child: Text(
              'PLEASE WAIT !!',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: appColor),
              textAlign: TextAlign.center,
            ),
          ),
          const Center(
            child: CircleAvatar(
              backgroundColor: Colors.white,
              radius: 50.0,
              child: CircleAvatar(
                backgroundImage: AssetImage('assets/images/logo.png'),
                radius: 49.0,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          Center(
            child: Text(
              'LOADING...',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: appColor),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget topImage(BuildContext context){
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.network(
              topImageUrl!, // Use your own image path
              fit: BoxFit.fill,

            ),
          ),

          // Notification Icon (top-right)
          Positioned(
            top: 30,
            right: 20,
            child: GestureDetector(
              onTap: (){
                Get.to(ShowNotification());
              },
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  // color: Colors.white.withOpacity(0.2),
                  color: backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget banner() {
    return  Container(
      padding: const EdgeInsets.fromLTRB(1, 1, 1, 1),
      margin: const EdgeInsets.fromLTRB(10, 1, 10, 1),
      decoration: const BoxDecoration(
          borderRadius:  BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(15),
              bottomRight: Radius.circular(15)),
          color: Colors.white),
      child: Column(
        children: [
          CarouselSlider(
            items: bannerImages
                .map(
                  (item) => GestureDetector(
                    onTap: (){
                      Get.to(()=>AppWebViews(
                          url: bannerLinks[currentIndex],
                          title:'OpenCT'
                      ));
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                                      borderRadius: BorderRadius.circular(15.0),
                                      child: Image.network(
                      item,
                      fit: BoxFit.fill,
                      width: double.infinity,
                                      ),
                                    ),
                    ),
                  ),
            )
                .toList(),
            carouselController: carouselController,
            options: CarouselOptions(
              scrollPhysics: const BouncingScrollPhysics(),
              autoPlay: true,

              aspectRatio: 2,
              viewportFraction: 1,
              height: 160,
              onPageChanged: (index, reason) {
                setState(() {
                  currentIndex = index;
                });
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: bannerImages.asMap().entries.map((entry) {
              return GestureDetector(
                onTap: () => carouselController.animateToPage(entry.key),
                child: Container(
                  width: 12.0,
                  height: 12.0,
                  margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (Theme.of(context).brightness == Brightness.dark
                          ? appColor
                          : appColor)
                          .withOpacity(currentIndex == entry.key ? 1 : 0.3)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget strangerUI(BuildContext context){
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Flex(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        direction:Axis.horizontal ,
        children: [
          Flexible(
            flex: 1,
            child: GestureDetector(
              onTap: (){
                openComingSoonDialog();
              },
              child: Container(
                width: 170,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(2, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 45, // Adjust size as needed
                      height: 45,
                      decoration: BoxDecoration(
                        color: Color(0xFF08B7DB), // Hex color
                        shape: BoxShape.circle,   // Makes it round
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/twb_call.png',
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Talk with Buddy',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Flexible(
            flex: 1,
            child: GestureDetector(
              onTap: (){
                showAnonymousFriendDialog(context);
              },
              child: Container(
                width: 170,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(2, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 45, // Adjust size as needed
                      height: 45,
                      decoration: BoxDecoration(
                        color: Color(0xFF497FEA), // Hex color
                        shape: BoxShape.circle,   // Makes it round
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/twb_msg.png',
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Chat with Buddy',
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

    );
  }

  Widget strangerUIOld(BuildContext context){
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Wrap(
        spacing: 20,
        runSpacing: 6,
        children: [
          GestureDetector(
            onTap: (){
              openComingSoonDialog();
            },
            child: Container(
              width: 170,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(2, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 45, // Adjust size as needed
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFF08B7DB), // Hex color
                      shape: BoxShape.circle,   // Makes it round
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/twb_call.png',
                        height: 20,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Talk with Buddy',
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          GestureDetector(
            onTap: (){
              showAnonymousFriendDialog(context);
            },
            child: Container(
              width: 170,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(2, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 45, // Adjust size as needed
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFF497FEA), // Hex color
                      shape: BoxShape.circle,   // Makes it round
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/twb_msg.png',
                        height: 20,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chat with Buddy',
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

    );
  }

  Widget expertsUI(BuildContext context){
    return GestureDetector(
      onTap: (){
        Get.to(TalkWithExpertsHome());
      },
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Wrap(
          spacing: 20,
          runSpacing: 12,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.fromLTRB(10,10,10,10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(2, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40, // Adjust size as needed
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(0xFFEA992C), // Hex color ##
                          shape: BoxShape.circle,   // Makes it round
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/twb_call.png',
                            height: 18,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      SizedBox(height: 5,),
                      Text(
                        'TALK WITH EXPERTS',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Distress center',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Image.asset(
                    'assets/images/talk_with_expert.png',
                    height: 85,
                  ),

                ],
              ),
            ),


          ],
        ),

      ),
    );
  }

  Widget eventsUI(BuildContext context){
    return GestureDetector(
      onTap: (){
        Get.to(EventsHome());
      },
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Wrap(
          spacing: 20,
          runSpacing: 12,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.fromLTRB(10,10,10,10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(2, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40, // Adjust size as needed
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(0xFFF23B57), // Hex color #
                          shape: BoxShape.circle,   // Makes it round
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/events_logo.png',
                            height: 20,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      SizedBox(height: 5,),
                      Text(
                        'ZenConnect',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Live Events',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Image.asset(
                    'assets/images/events_main.png',
                    height: 85,
                  ),

                ],
              ),
            ),


          ],
        ),

      ),
    );
  }

  Widget categoryUI(BuildContext context){
    return Container(
      height: 125,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10,15,2,1),
      margin: const EdgeInsets.fromLTRB(10,2,10,10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(2, 4),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              if(categories[index].name == 'Music'){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MusicHome(),
                  ),
                );
              }

              if(categories[index].name == 'Podcast'){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MindSpaceHome(),
                  ),
                );
              }

              if(categories[index].name == 'Comic'){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TipsHome(),
                  ),
                );
              }

            },
            child: CategoryItem(category: categories[index]),
          );
        },
      ),
    );
  }

  Widget bottomBanner() {
    return  Container(
      padding: const EdgeInsets.fromLTRB(1, 1, 1, 1),
      margin: const EdgeInsets.fromLTRB(10, 1, 10, 1),
      decoration: const BoxDecoration(
          borderRadius:  BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(15),
              bottomRight: Radius.circular(15)),
          color: Colors.white),
      child: Column(
        children: [
          CarouselSlider(
            items: bottomBannerImages
                .map(
                  (item) => ClipRRect(
                borderRadius: BorderRadius.circular(15.0),
                child: Image.network(
                  item,
                  fit: BoxFit.fill,
                  width: double.infinity,
                ),
              ),
            )
                .toList(),
            carouselController: carouselControllerBottom,
            options: CarouselOptions(
              scrollPhysics: const BouncingScrollPhysics(),
              autoPlay: true,

              aspectRatio: 2,
              viewportFraction: 1,
              height: 210,
              onPageChanged: (index, reason) {
                setState(() {
                  currentIndexBottom = index;
                });
              },
            ),
          ),
          /*Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: bottomBannerImages.asMap().entries.map((entry) {
              return GestureDetector(
                onTap: () => carouselControllerBottom.animateToPage(entry.key),
                child: Container(
                  width: 32.0,
                  height: 12.0,
                  margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (Theme.of(context).brightness == Brightness.dark
                          ? appColor
                          : appColor)
                          .withOpacity(currentIndexBottom == entry.key ? 1 : 0.3)),
                ),
              );
            }).toList(),
          ),*/
        ],
      ),
    );
  }





  Future<void> callTopImageApi() async{
    var url = Uri.parse(ApiUrls.topImageURL);
   // print('Top Image URL $url');

    var response = await http.get(url);
   // print('Top Image RESPONSE: ${response.body}');
    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        topImageUrl = map['top_image'];
        callBannerApi();
        /*setState(() {
          dataLoaded = true;
        });*/

      }else {
        callBannerApi();
        /*setState(() {
          dataLoaded = true;
        });*/
      }
    }else {
      callBannerApi();
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }

  }

  Future<void> callBannerApi() async{
    var url = Uri.parse(ApiUrls.bannerURL);
    //print('BANNERS URL $url');

    var response = await http.get(url);
   // print("BANNERS RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['Banner_Details'];
        if (dataList.isNotEmpty){
          for (int i = 0; i < dataList.length; i++) {
            bannerImages.add(dataList[i]['banner_image']);
            bannerLinks.add(dataList[i]['link']);
          }
        }

      }
      callCategoryApi();
      /*setState(() {
        dataLoaded = true;
      });*/
    }

  }

  Future<void> callCategoryApi() async{
    var url = Uri.parse(ApiUrls.categoryURL);
   // print('CATEGORY URL $url');

    var response = await http.get(url);
   // print("CATEGORY RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['Banner_Details'];
        if (dataList.isNotEmpty){
          categories = dataList.map((data) => Category.fromJson(data)).toList();
        }

      }
      callBottomAdApi();
    }

  }


  Future<void> callBottomAdApi() async{
    var url = Uri.parse(ApiUrls.bottomAdURL);
   // print('BOTTOM BANNER URL $url');

    var response = await http.get(url);
   // print("BOTTOM BANNER RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['Banner_Details'];
        if (dataList.isNotEmpty){
          for (int i = 0; i < dataList.length; i++) {
            bottomBannerImages.add(dataList[i]['banner_image']);

          }
        }

      }

      setState(() {
        dataLoaded = true;
      });
    }

  }

  void showAnonymousFriendDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16,1,16,16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF00C6FF), // Light cyan
                  Color(0xFF0072FF), // Deep blue
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 50),
                    Text(
                      "Find & Make a friend",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    Image.asset(
                      'assets/images/dog.png', // Your cute dog image
                      height: 120,
                      fit: BoxFit.fill,
                    ),
                    SizedBox(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bulletText("Chat without fear of judgement or repercussions"),
                        bulletText("A place to express thoughts and feelings bluntly"),
                        bulletText("Safe and secure platform for open and honest conversation"),
                      ],
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Get.to(ChatWithBodyScreen());
                          // Do connect action
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          "Connect",
                          style: TextStyle(
                            color: Color(0xFF00C6FF),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: -10,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Helper for bullet text
  Widget bulletText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "• ",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void openComingSoonDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon or Image
            Center(
              child: Image.asset(
                'assets/images/coming.gif', // Make sure this path matches your file
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            // Title
          /*  Text(
              'Coming Soon!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: appColor,
              ),
            ),
            const SizedBox(height: 10),*/
            // Subtitle
            Text(
              'We are working hard on this feature.\nStay tuned!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 20),
            // OK button
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: appColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  'OKAY',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}


class CategoryItem extends StatelessWidget {
  final Category category;

  const CategoryItem({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: category.logoUrl,
              height: 80,
              width: 100,
              fit: BoxFit.cover,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey[700]!,
                highlightColor: Colors.grey[500]!,
                child: Container(
                  height: 80,
                  width: 100,
                  color: Colors.grey,
                ),
              ),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),
          ),
          /*const SizedBox(height: 8),
          Text(
            category.name,
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),*/
        ],
      ),
    );
  }
}
