

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/global_constants.dart';
import 'package:openct/utils/loading_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  File? _image;
  String? _gender;
  String? _dob;
  String? _name;
  String? _avatar;
  bool imageSelected = false;
  bool dataLoaded = false;

  TextEditingController nameController = TextEditingController();

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        imageSelected = true;
      });
    }
  }

  Future<void> _pickGender() async {
    String? selectedGender = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Select Gender"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text("Male"),
                onTap: () => Navigator.pop(context, "Male"),
              ),
              ListTile(
                title: Text("Female"),
                onTap: () => Navigator.pop(context, "Female"),
              ),
              ListTile(
                title: Text("Other"),
                onTap: () => Navigator.pop(context, "Other"),
              ),
            ],
          ),
        );
      },
    );
    if (selectedGender != null) {
      setState(() {
        _gender = selectedGender;
      });
    }
  }

  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        _dob = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
      });
    }
  }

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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 20.0, right: 20,top: 50),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Set Profile", style: TextStyle(color: Colors.black, fontSize: 19)),
                SizedBox(height: 20),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: NetworkImage(_avatar!),
                ),
                SizedBox(height: 10),
                TextButton(
                 // onPressed: _pickImage,
                  onPressed: openAvatarImages,
                  child: Text("Choose Avatar", style: TextStyle(color: Colors.blue)),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: "Enter Nickname",
                    // suffixIcon: Icon(Icons.check_circle, color: Colors.green),
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                GestureDetector(
                  onTap: _pickGender,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_gender ?? "Who are you?", style: TextStyle(color: Colors.black54)),
                        Text("Select", style: TextStyle(color: Colors.blue)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_dob ?? "Date of Birth", style: TextStyle(color: Colors.black54)),
                        Icon(Icons.cake, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 50),
                ElevatedButton(
                  onPressed: () {
                    if(nameController.text.isEmpty){
                      Get.snackbar(
                          "INVALID!!",
                          "Please Enter Nickname",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white
                      );
                      return;
                    }
          
                   /* if(!imageSelected){
                      Get.snackbar(
                          "INVALID!!",
                          "Please Pick an Avatar",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white
                      );
                      return;
                    }*/
          
                    if(_gender == null){
                      Get.snackbar(
                          "INVALID!!",
                          "Please Select Who are you",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white
                      );
                      return;
                    }
          
                    if(_dob == null){
                      Get.snackbar(
                          "INVALID!!",
                          "Please Select Date of birth",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white
                      );
                      return;
                    }
                    FocusScope.of(context).unfocus();
                    callRegisterAPI();
          
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: Text(
                    "SAVE",
                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ) : Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> callRegisterAPI() async{

    LoadingDialog.newDialog(context);
    var url = Uri.parse(ApiUrls.userProfileUpdateURL);
    //print('userProfileUpdateURL URL $url');

    Map requestData = {
      'user_id': GlobalConstants.userId,
      'avatar': _avatar,
      'dob': _dob,
      'who_r_u': _gender,
      'user_name':  nameController.text.toString()
    };

    String requestBody = json.encode(requestData);

    var response = await http.post(url, body: requestBody, headers: {"Content-Type": "application/json"},);
    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
    //  print('userProfileUpdateURL Response ${response.body}');
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString(SharedPrefs.userAvatar, _avatar!);
        await prefs.setString(SharedPrefs.userName, nameController.text.toString());
        Get.snackbar(
            "UPDATED",
            'Profile Updated Successfully!!',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white
        );
      //  Get.back();
       // Get.offAll(() => const Dashboard());
      } else {
        Get.snackbar(
            "ERROR!!",
            map['message'],
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white
        );
      }

    }else{
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }

  Future<void> loadUserDetails() async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(SharedPrefs.userId);
    var url = Uri.parse('${ApiUrls.userProfileURL}?user_id=${id!}');
  //  print('USER PROFILE URL $url');

    var response = await http.get(url);
  //  print("USER PROFILE RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        _avatar = map['user_profile']['avatar'].toString();
        _gender = map['user_profile']['who_r_u'].toString();
        _name = map['user_profile']['user_name'].toString();
        _dob = map['user_profile']['dob'].toString();
        nameController.text = _name!;
       // nameController.text = _name!;

      }

      setState(() {
        dataLoaded = true;
      });


    }

  }

  Future<List<String>> fetchImageUrls() async {
    await Future.delayed(Duration(seconds: 2)); // Simulate network delay
    return [
      'https://betatek.in/openct/admin/api2/profiles/1.png',
      'https://betatek.in/openct/admin/api2/profiles/2.png',
      'https://betatek.in/openct/admin/api2/profiles/3.png',
      'https://betatek.in/openct/admin/api2/profiles/4.png',
      'https://betatek.in/openct/admin/api2/profiles/5.png',
      'https://betatek.in/openct/admin/api2/profiles/6.png',
      'https://betatek.in/openct/admin/api2/profiles/7.png',
      'https://betatek.in/openct/admin/api2/profiles/8.png',
      'https://betatek.in/openct/admin/api2/profiles/9.png',
      'https://betatek.in/openct/admin/api2/profiles/10.png',
      'https://betatek.in/openct/admin/api2/profiles/11.png',
      'https://betatek.in/openct/admin/api2/profiles/12.png',
    ];
  }

  void openAvatarImages() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return FutureBuilder<List<String>>(
          future: fetchImageUrls(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: GridView.builder(
                  itemCount: 6,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemBuilder: (_, __) => Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              );
            } else if (snapshot.hasError) {
              return Center(child: Text("Error loading images"));
            } else {
              final images = snapshot.data!;
              return GridView.builder(
                padding: EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  final imageUrl = images[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _avatar = imageUrl;
                      });
                      Navigator.pop(context);
                    },
                    child: CircleAvatar(
                      backgroundImage: NetworkImage(imageUrl),
                      radius: 40,
                    ),
                  );
                },
              );
            }
          },
        );
      },
    );
  }

  /*
  I want to open a bottom sheet on a button click
  I will get images from an API
  I want to show those images in circular shape in grid view
  if user select an image the image link should be selected and show in a widget which will be above the button
  need flutter code for this

  */

}
