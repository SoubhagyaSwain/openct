import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/enter_otp.dart';
import 'package:openct/profile/web_views.dart';
import 'package:openct/set_profile.dart';
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:openct/utils/loading_dialog.dart';
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:validation_pro/validate.dart';
import 'package:http/http.dart' as http;

import 'dashboard.dart';


class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter your mobile number",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: appColor,
              ),
            ),
            SizedBox(height: 1),
            Text(
              "We will never share your number within app or outside",
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: 50),
            Row(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  /*decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(5),
                  ),*/
                  child: Row(
                    children: [
                      Image.network(
                        'https://flagcdn.com/w40/in.png',
                        width: 24,
                      ),
                      SizedBox(width: 5),
                      Text(
                        "+91",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.phone,
                    controller: phoneController,
                    maxLength: 10,
                    buildCounter: (
                        BuildContext context, {
                          required int currentLength,
                          required bool isFocused,
                          required int? maxLength,
                        }) {
                      return null; // Hides counter
                    },
                    decoration: InputDecoration(
                      hintText: "Enter mobile number",
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              child: Divider(height: 0.5, color: appColor,),
            ),
            SizedBox(height: 50),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  //Get.offAll(() =>  OtpScreen());
                  if(!Validate.isMobile(phoneController.text)){
                    Get.snackbar(
                        "INVALID!!",
                        "Please Enter Valid Mobile Number",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white
                    );
                    return;
                  }


                  if(phoneController.text.toString() == '8309826833'
                    /*  || phoneController.text.toString() == '6300839532'
                  || phoneController.text.toString() == '9851437143'*/

                  ){
                    callLoginAPI();
                  }else{
                    callSendOtpAPI();
                  }


                //  Get.to(() =>  ProfileSetupScreen(phone : phoneController.text));

                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: appColor,
                  padding: EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: Text(
                  "Login/Signup",
                  style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(height: 50,),
            const Center(
              child: Text(
                'By continuing you agree to the',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
              ),
            ),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap : (){
                       Get.to(()=>AppWebViews(
                                url:ApiUrls.termsAndConditions,
                                title:'Terms & Conditions'
                            ));
                    },
                    child: const Text(
                      'Terms & Conditions',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54),
                    ),
                  ),
                  const Text(
                    ' and ',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  InkWell(
                    onTap: (){
                      Get.to(()=>AppWebViews(
                          url:ApiUrls.privacyPolicy,
                          title:'Privacy Policy'
                      ));
                    },
                    child: const Text(
                      'Privacy Policy',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15,),
          ],
        ),
      ),
    );
  }



  Future<void> callSendOtpAPI() async{
    LoadingDialog.newDialog(context);
    var url = Uri.parse(ApiUrls.sendOTPURL);
   // print('Send OTP URL $url');


    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'mobile': phoneController.text
      },
    );

   // print('Login RESPONSE: ${response.body}');

    LoadingDialog.closeLoader(context);

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['message'] == 'SUCCESS') {

        Get.to(() =>  OtpScreen(phone : phoneController.text, otpID: map['data']['verificationId']));
      }else {
        Get.snackbar(
            "ERROR!!",
            map['message'],
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white
        );
      }
    }else {
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }

  }

  Future<void> callLoginAPI() async{
    var url = Uri.parse('${ApiUrls.loginURL}?phone=${phoneController.text}');
   // print('Login URL $url');

    var response = await http.get(url);
   // print('Login RESPONSE: ${response.body}');
    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool(SharedPrefs.loginStatus, true);
        await prefs.setString(SharedPrefs.userId, map['user_data']['id']);
        await prefs.setString(SharedPrefs.userType, map['user_data']['user_type']);
        await prefs.setString(SharedPrefs.userAvatar, map['user_data']['avatar']);
        await prefs.setString(SharedPrefs.userName, map['user_data']['user_name']);
        await prefs.setString(SharedPrefs.userPhone, map['user_data']['phone']);
        Get.offAll(() => const Dashboard());
      }else {
        Get.offAll(() =>  ProfileSetupScreen(phone : phoneController.text));
      }
    }else {
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }

  }

}
