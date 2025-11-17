import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/profile/web_views.dart';
import 'package:openct/set_profile.dart';
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/loading_dialog.dart';
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:http/http.dart' as http;

import 'dashboard.dart';



class OtpScreen extends StatefulWidget {

  final String phone;
  final String otpID;
  const OtpScreen({super.key, required this.phone, required this.otpID});
  
  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with CodeAutoFill {
  String otpCode = "";

  @override
  void codeUpdated() {
    setState(() {
      otpCode = code ?? "";
    });
  }

  @override
  void initState() {
    super.initState();
    listenForCode();
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Enter verification code",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 5),
            Text(
              "We have sent you a 4 digit verification code on",
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5),
            Text(
              "+91 ${widget.phone}",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: PinFieldAutoFill(
                codeLength: 4,
                currentCode: otpCode,
                onCodeChanged: (code) {
                  setState(() {
                    otpCode = code ?? "";
                  });
                },
              ),
            ),
            SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {},
                child: Text(
                  "Resend",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ),
            SizedBox(height: 50),
            ElevatedButton(
              onPressed: () {
                if(otpCode.isEmpty || otpCode.length<4){
                  Get.snackbar(
                      "INVALID!!",
                      "Please Enter Valid OTP",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white
                  );
                  return;
                }
                callVerifyOtpAPI();

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: Text(
                "VERIFY",
                style: TextStyle(fontSize: 19, color: Colors.white, fontWeight: FontWeight.bold),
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

  Future<void> callVerifyOtpAPI() async{
    LoadingDialog.newDialog(context);
    var url = Uri.parse('${ApiUrls.verifyOTPURL}?verificationId=${widget.otpID}&otp=$otpCode');
   // print('Verify OTP URL $url');

    var response = await http.get(url);
   // print('Verify OTP RESPONSE: ${response.body}');

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['message'] == 'SUCCESS') {
        callLoginAPI();
      }else {
        LoadingDialog.closeLoader(context);
        Get.snackbar(
            "ERROR!!",
            map['message'],
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white
        );
      }
    }else {
      LoadingDialog.closeLoader(context);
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
    var url = Uri.parse('${ApiUrls.loginURL}?phone=${widget.phone}');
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
        Get.offAll(() =>  ProfileSetupScreen(phone : widget.phone));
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
