import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/home/events/my_event_bookings.dart';
import 'package:openct/profile/blocked_users.dart';
import 'package:openct/profile/web_views.dart';
import 'package:openct/utils/loading_dialog.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import '../login.dart';
import '../utils/api_urls.dart';
import '../utils/app_colors.dart';
import '../utils/global_constants.dart';
import '../utils/shared_prefs.dart';

class SettingsHome extends StatefulWidget {
  const SettingsHome({super.key});

  @override
  State<SettingsHome> createState() => _SettingsHomeState();
}

class _SettingsHomeState extends State<SettingsHome> {
  @override
  Widget build(BuildContext context) {
    final List<String> options = [
      'My Bookings',
      'Blocked accounts',
      'Share openCT',
      'Rate openCT',
      'Help & Support',
      'Privacy policy',
      'Terms of use',
      'Logout',
      'Delete account',

    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.separated(
        itemCount: options.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          return ListTile(
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4,vertical: 2),
              child: Text(
                options[index],
                style: const TextStyle(fontSize: 16),
              ),
            ),
            onTap: () {
              // Handle tap
              debugPrint('${options[index]} tapped');

              if(options[index] == 'Terms of use'){
                Get.to(()=>AppWebViews(
                    url:ApiUrls.termsAndConditions,
                    title:'Terms of use'
                ));
              }

              if(options[index] == 'Privacy policy'){
                Get.to(()=>AppWebViews(
                    url:ApiUrls.privacyPolicy,
                    title:'Privacy policy'
                ));
              }

              if(options[index] == 'Help & Support'){
                Get.to(()=>AppWebViews(
                    url:ApiUrls.aboutUs,
                    title:'Help & Support'
                ));
              }

              if(options[index] == 'Share openCT'){
                shareApp();
              }

              if(options[index] == 'Rate openCT'){
                openPlayStore();
              }

              if(options[index] == 'Logout'){
                openLogoutDialog();
              }

              if(options[index] == 'Delete account'){
                openDeleteDialog();
              }

              if(options[index] == 'Blocked accounts'){
                Get.to(() =>BlockedAccountsScreen());
              }

              if(options[index] == 'My Bookings'){
                Get.to(() =>MyEventBookings());
              }

            },
          );
        },
      ),
    );
  }

  void openPlayStore() async {
    final Uri url = Uri.parse('https://play.google.com/store/apps/details?id=com.open.ct.openct');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  void shareApp(){
    const String appLink = 'https://play.google.com/store/apps/details?id=com.open.ct.openct'; // Replace with your actual app link
    const String message = 'Check out this awesome app: $appLink';
    Share.share(message);
  }

  void logOutUser() async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(SharedPrefs.loginStatus, false);
    await prefs.setBool(SharedPrefs.firebaseTokenStatus, false);
    Get.offAll(() => const Login());
  }

  void openLogoutDialog(){
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,

        title: Text(
          'LOGOUT !!!',
          textAlign: TextAlign.center,
          style:  TextStyle(
            fontWeight: FontWeight.bold, color: appColor, fontSize: 22,),
        ),
        content: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 35.0,
                  child: CircleAvatar(
                    backgroundImage: AssetImage('assets/images/logout.png'),
                    radius: 33.0,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 10,),
              Center(
                child: Text(
                  'Are You sure you want to Logout?',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: Colors.black45),
                  textAlign: TextAlign.center,
                ),
              ),


            ],
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10)),
                    color: Colors.red),
                child: InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(35, 7, 35, 5),
                    child: Text(
                      'NO',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              Container(
                decoration:  BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10)),
                    color: appColor),
                child: InkWell(
                  onTap: () {
                    logOutUser();
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(25, 7, 25, 5),
                    child: Text(
                      'YES',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void openDeleteDialog(){
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,

        title: Text(
          'DELETE !!!',
          textAlign: TextAlign.center,
          style:  TextStyle(
            fontWeight: FontWeight.bold, color: appColor, fontSize: 22,),
        ),
        content: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 35.0,
                  child: CircleAvatar(
                    backgroundImage: AssetImage('assets/images/delete.png'),
                    radius: 33.0,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 10,),
              Center(
                child: Text(
                  'Are You sure you want to Delete your account?',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: Colors.black45),
                  textAlign: TextAlign.center,
                ),
              ),


            ],
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10)),
                    color: Colors.red),
                child: InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(35, 7, 35, 5),
                    child: Text(
                      'NO',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10)),
                    color: Colors.indigo),
                child: InkWell(
                  onTap: () {

                    callDeleteUserAPI();
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(25, 7, 25, 5),
                    child: Text(
                      'YES',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> callDeleteUserAPI() async{
    LoadingDialog.newDialog(context);
    String url = '${ApiUrls.deleteUserURL}?user_id=${GlobalConstants.userId}';
    debugPrint('delete user URL: $url');
    final response = await http.get(Uri.parse(url));
    debugPrint('delete user Response: ${response.body}');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == '1') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account Deleted')));
        logOutUser(); // Refresh list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Failed')));
      }
    }
  }

}
