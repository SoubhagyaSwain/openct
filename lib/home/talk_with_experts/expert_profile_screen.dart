import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:http/http.dart' as http;
import '../../models/expert.dart';
import '../../utils/api_urls.dart';
import 'book_session.dart';

class ExpertProfileScreen extends StatefulWidget {
  final Expert expert;
  const ExpertProfileScreen({super.key, required this.expert});

  @override
  _ExpertProfileScreenState createState() => _ExpertProfileScreenState();
}

class _ExpertProfileScreenState extends State<ExpertProfileScreen> {
    String qualification = '';
    String about = '';
    String address = '';
    String expertise = '';

  final List<String> expertiseList = [
    "Guilt and shame",
    "ADHD",
    "Stress",
  ];

  bool _showBottomBar = false;

  @override
  void initState() {
    super.initState();
    getExpertDetails();

    // Trigger the animation after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _showBottomBar = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomSheet: AnimatedSlide(
        duration: Duration(milliseconds: 500),
        offset: _showBottomBar ? Offset(0, 0) : Offset(0, 1),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          duration: Duration(milliseconds: 500),
          opacity: _showBottomBar ? 1 : 0,
          child: Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.blue.shade400,
              borderRadius: BorderRadius.circular(12),

            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children:  [
                    Text(
                      '₹ ${widget.expert.price}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'for ${widget.expert.duration} consultation',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    Get.to(BookSessionScreen());
                  },
                  child: Text(
                    'Book Session',
                    style:
                        TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      appBar: AppBar(
        title: Text("Expert Details"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(left: 16, right: 16, bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Picture
            /*  Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage('https://randomuser.me/api/portraits/women/65.jpg'), // Replace with your asset
                ),
              ),
              SizedBox(height: 16),*/

            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                          'assets/images/e_bg.png'),
                      // Add your leafy image here
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(
                        widget.expert.imageUrl), // Profile picture
                  ),
                ),
              ],
            ),
            SizedBox(height: 50), // Add extra space after stack

            // Name and Degree
            Center(
              child: Text(
                widget.expert.name,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Text(
                qualification,
                style: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 12),

            // Experience & Languages
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/list.png',
                  /*height: 500,
                    width: 500,*/
                ),
                SizedBox(width: 4),
                Text('${widget.expert.experience} years experience'),
                SizedBox(width: 16),
                Image.asset(
                  'assets/images/lan.png',
                  /*height: 500,
                    width: 500,*/
                ),
                SizedBox(width: 4),
                Text(widget.expert.languages),
              ],
            ),
            SizedBox(height: 10),

            Divider(
              color: backgroundColor,
              thickness: 5,
            ),
            SizedBox(height: 10),
            // Expertise
            Text(
              'Expertise in',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 15),
            /*Container(
              margin: EdgeInsets.only(right: 10),
              padding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue),
                color: Colors.blue.shade50,
              ),
              child: Row(
                children: [
                  Icon(Icons.sentiment_satisfied_alt,
                      size: 18, color: Colors.orange),
                  SizedBox(width: 6),
                  Text(expertise),
                ],
              ),
            ),*/
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 1,
                itemBuilder: (context, index) {
                  return Container(
                    margin: EdgeInsets.only(right: 10),
                    padding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue),
                      color: Colors.blue.shade50,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.sentiment_satisfied_alt,
                            size: 18, color: Colors.orange),
                        SizedBox(width: 6),
                        Text(expertise),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),

            // About
            Text(
              'About',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 15),
            Text(
              about,
            ),
            SizedBox(height: 10),

            // Video section
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(
                        'https://randomuser.me/api/portraits/women/44.jpg'),
                    // Replace with actual asset
                    fit: BoxFit.cover,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.play_circle_fill,
                      color: Colors.white, size: 64),
                ),
              ),
            ),
            SizedBox(height: 20),

            // Clinic Address
            Text(
              'Clinic Address',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.blue),
                SizedBox(width: 8),
                Expanded(child: Text(address)),
              ],
            ),
            SizedBox(height: 20),

            // Testimonials
            Text(
              'Testimonials',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            _testimonialCard("It’s a wonderful session"),
            SizedBox(height: 10),
            _testimonialCard(
              "I never realized how important self-care is until this session. Big thanks to my therapist. Grateful Time to prioritize 'me time' and recharge. Grateful for the eye-opening discussion!",
            ),
            SizedBox(height: 20),

            // Load More
            Center(
              child: TextButton(
                onPressed: () {
                  // Action on load more
                },
                child: Text("Load More"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _testimonialCard(String text) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xffE9F0FF), //#E9F0FF
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text),
    );
  }

  Future<void> getExpertDetails() async{
    var url = Uri.parse('${ApiUrls.expertDetailsURL}?id=${widget.expert.id}');
   // print('EXPERTS LIST URL $url');

    var response = await http.get(url);
   // print("EXPERTS LIST RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['talk_experts'];
        if (dataList.isNotEmpty) {
          address = dataList[0] ['address'];
          about = dataList[0] ['about'];
          qualification = dataList[0] ['qualification'];
          expertise = dataList[0] ['expertise'];
        }
      }
      setState(() {

      });
    }
  }
}
/*



*/
