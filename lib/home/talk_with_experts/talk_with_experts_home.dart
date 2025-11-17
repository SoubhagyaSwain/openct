import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/home/talk_with_experts/expert_profile_screen.dart';
import '../../models/expert.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_colors.dart';
import 'book_session.dart';

class TalkWithExpertsHome extends StatefulWidget {
  const TalkWithExpertsHome({super.key});

  @override
  _TalkWithExpertsHomeState createState() => _TalkWithExpertsHomeState();
}

class _TalkWithExpertsHomeState extends State<TalkWithExpertsHome> {
  List<Expert> experts = [];
  CarouselSliderController carouselController = CarouselSliderController();
  List<String> bannerImages = [];
  List<String> bannerLinks = [];
  int currentIndex = 0;
  bool dataLoaded = false;

  @override
  void initState() {
    super.initState();
    _fetchExperts();
    callBannerApi();
  }

  void _fetchExperts() async {
    // Replace this with actual API call
    await Future.delayed(Duration(seconds: 1));
    var url = Uri.parse(ApiUrls.expertsListURL);
 //   print('EXPERTS LIST URL $url');

    var response = await http.get(url);
 //   print("EXPERTS LIST RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['talk_experts'];
        if (dataList.isNotEmpty) {
          experts = dataList.map((data) => Expert.fromJson(data)).toList();
        }
      }
      setState(() {

      });
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Talk with Experts"),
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
      body: Column(
        children: [
          dataLoaded ? banner() : SizedBox(),
          Expanded(
            child: ListView.builder(
              itemCount: experts.length,
              itemBuilder: (context, index) {
                return _buildExpertCard(experts[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget banner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(1, 1, 1, 1),
      margin: const EdgeInsets.fromLTRB(10, 1, 10, 1),
      decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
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
                  (item) => Padding(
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
                )
                .toList(),
            carouselController: carouselController,
            options: CarouselOptions(
              scrollPhysics: const BouncingScrollPhysics(),
              autoPlay: true,
              aspectRatio: 2,
              viewportFraction: 1,
              height: 120,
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

  Widget _buildBannerCarousel() {
    return Container(
      height: 120,
      padding: EdgeInsets.symmetric(vertical: 12),
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.85),
        itemCount: 3,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.teal[400],
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Sleep Hygiene",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                  Text("Online Workshop",
                      style: TextStyle(color: Colors.white)),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.white, size: 14),
                      SizedBox(width: 5),
                      Text("Sunday, 18 August 2024",
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                      SizedBox(width: 10),
                      Icon(Icons.access_time, color: Colors.white, size: 14),
                      SizedBox(width: 5),
                      Text("11:00 am",
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpertCard(Expert expert) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: GestureDetector(
        onTap: (){
          Get.to(ExpertProfileScreen(expert: expert));
        },
        child: Padding(
          padding: EdgeInsets.only(left: 0, right: 0, top: 12),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      expert.imageUrl,
                      width: 80,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expert.name,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(expert.languages),
                        Text(expert.experience+' yr of experience'),
                        Text(
                          expert.specialties,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                        SizedBox(height: 4),
                      ],
                    ),
                  )
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xFFECF2FF), //#ECF2FF
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Color(0xFF497FEA)),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(2, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        color: Colors.blueAccent, size: 16),
                    SizedBox(width: 6),
                    Text("Next Available Slot: ",
                        style: TextStyle(color: Colors.black54)),
                    Text(
                      expert.availability,
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Container(
                padding:
                    EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 12),
                color: Color(0xFFECF2FF), //#497FEA1F
                width: MediaQuery.of(context).size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "₹ ${expert.price}\nfor ${expert.duration} consultation",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Handle booking action
                      },
                      style: ElevatedButton.styleFrom(
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        backgroundColor: appColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: GestureDetector(
                        onTap: (){
                          Get.to(BookSessionScreen());
                        },
                        child: Text(
                          "Book a Session",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> callBannerApi() async {
    var url = Uri.parse(ApiUrls.expertBannerURL);
  //  print('BANNERS URL $url');

    var response = await http.get(url);
   // print("BANNERS RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['Banner_Details'];
        if (dataList.isNotEmpty) {
          for (int i = 0; i < dataList.length; i++) {
            bannerImages.add(dataList[i]['banner_image']);
            bannerLinks.add(dataList[i]['link']);
          }
        }
      }
      setState(() {
        dataLoaded = true;
      });
    }
  }
}
