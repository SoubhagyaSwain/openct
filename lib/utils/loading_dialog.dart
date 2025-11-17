import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_colors.dart';



class LoadingDialog{


  static void closeLoader(BuildContext context){
    //Get.back();
    Navigator.pop(context);
  }

  static void newDialog(BuildContext context){
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            title: const Text('PLEASE WAIT !!',textAlign: TextAlign.center,),
            content: Container(
              height: MediaQuery.of(context).size.height / 5,
              color: Colors.white,
              child: Column(
                children: [
                  Center(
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
            ),
          );
        });
  }

  static Widget preLoader(BuildContext context){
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





}