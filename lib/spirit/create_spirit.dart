import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:openct/spirit/spirit_screen.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:openct/utils/global_constants.dart';
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/loading_dialog.dart';
import 'package:http/http.dart' as http;
import '../models/spirit_category.dart';

class CreatePostScreen extends StatefulWidget {
 final List<CategoryModel> categories;

 const CreatePostScreen({Key? key,required this.categories}) : super(key: key);

  @override
  _CreatePostScreenState createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  TextEditingController postController = TextEditingController();
  String? selectedCategory; // To track which category is selected
  String? selectedCategoryID; // To track which category id is selected

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();







  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Create Post', style: TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {
              if(postController.text.isEmpty){
                Get.snackbar(
                    "INVALID!!",
                    "Please Enter Post",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white
                );
                return;
              }
              if(selectedCategory == null){
                Get.snackbar(
                    "INVALID!!",
                    "Please Select a Category",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white
                );
                return;
              }

              callSpiritPostAPI();
            },
            child: Text(
              "POST",
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(GlobalConstants.userImage), // your profile image URL
                  ),
                  SizedBox(width: 10),
                  Text(
                    GlobalConstants.userName,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              SizedBox(height: 20),
              TextField(
                maxLines: 12,
                controller: postController,
                decoration: InputDecoration(
                  hintText: "What is in your mind...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: postBackgroundColor,
                ),
              ),
              SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  // Add photo action
                  _pickImage();
                },
                icon: Icon(Icons.photo),
                label: Text('Add a photo'),
              ),
              if (_selectedImage != null) ...[
                SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 10),
              ],
              SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: widget.categories.map((category) {
                  final isSelected = selectedCategory == category.name;
                  return OutlinedButton(
                    onPressed: () {
                      setState(() {
                        selectedCategory = category.name;
                        selectedCategoryID = category.id;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isSelected ? Colors.blue : Colors.transparent,
                      side: BorderSide(
                        color: isSelected ? Colors.blue : Colors.grey,
                      ),
                      shape: StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      CircleAvatar(
                      radius: 10,
                      backgroundImage: NetworkImage(category.logoUrl), // your profile image URL
                    ),
                        SizedBox(width: 6),
                        Text(
                          category.name,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
        
            ],
          ),
        ),
      ),
    );
  }



  Future<void> callSpiritPostAPI() async{

    LoadingDialog.newDialog(context);
    var url = Uri.parse(ApiUrls.createSpiritPostURL);
   // print('Create Spirit URL $url');

    var request = http.MultipartRequest('POST', url);

   // if(_selectedImage != null)
  //  print('Create Spirit Image Path ${_selectedImage!.path}');

    request.fields['user_id'] = GlobalConstants.userId;
    request.fields['post'] = postController.text;
    request.fields['cat_id'] = selectedCategoryID!;
    if(_selectedImage == null){
      request.fields['image'] = '';
    }else{
      request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));
    }
    var response = await request.send();
    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
      var responseBody = await response.stream.bytesToString();
      //print('Create Spirit Response $responseBody');
      Map<String, dynamic> map = jsonDecode(responseBody);
      if (map['status'] == '1') {
        Get.back(result: true);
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

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickImageBoth() async {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('Camera'),
              onTap: () async {
                Navigator.pop(context);
                final pickedFile = await _picker.pickImage(source: ImageSource.camera);
                File tempImage = File(pickedFile!.path);
                File correctedImage = await fixImageRotation(tempImage); // <<< fix rotation here

                setState(() {
                  _selectedImage = correctedImage;
                });

                /*if (pickedFile != null) {
                  setState(() {
                    _selectedImage = File(pickedFile.path);
                  });
                }*/
              },
            ),
            ListTile(
              leading: Icon(Icons.photo),
              title: Text('Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  setState(() {
                    _selectedImage = File(pickedFile.path);
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<File> fixImageRotation(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final originalImage = img.decodeImage(bytes);

    if (originalImage == null) return imageFile; // safety check

    final fixedImage = img.bakeOrientation(originalImage);
    final fixedFile = await imageFile.writeAsBytes(img.encodeJpg(fixedImage));

    return fixedFile;
  }
}

