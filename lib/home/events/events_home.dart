
import 'dart:convert';

import 'package:carousel_slider/carousel_controller.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:openct/home/events/event_details.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_colors.dart';

class EventsHome extends StatefulWidget {
  const EventsHome({super.key});

  @override
  State<EventsHome> createState() => _EventsHomeState();
}

class _EventsHomeState extends State<EventsHome> {

  CarouselSliderController carouselController = CarouselSliderController();
  List<String> bannerImages = [];
  List<String> bannerLinks = [];
  int currentIndex = 0;
  bool dataLoaded = false;

  final List<Event> events = [];

  @override
  void initState() {
    super.initState();
    callBannerApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      /*appBar: AppBar(
        title: Text("Events"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),*/
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            dataLoaded ? banner() : SizedBox(),
            SizedBox(height: 20),
            if(dataLoaded)...[
              ...events.map((event) => _buildEventCard(event)).toList() ,
            ]else...[
              _buildEventShimmer(),
            ]
        
        
          ],
        ),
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

  Future<void> callBannerApi() async {
    var url = Uri.parse(ApiUrls.eventBannerURL);
   // print('BANNERS URL $url');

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
      callEventListAPI();
    }
  }

  Future<void> callEventListAPI() async {
    var url = Uri.parse(ApiUrls.eventsListURL);
   // print('BANNERS URL $url');

    var response = await http.get(url);
   // print("EVENTS RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['events'];
        if (dataList.isNotEmpty) {
          for (int i = 0; i < dataList.length; i++) {
            Event event = Event(
                id: dataList[i]['id'].toString(),
                title: dataList[i]['title'],
                ageRange: dataList[i]['book_now'],
                date: dataList[i]['date'],
                location: dataList[i]['location'],
                price: dataList[i]['amount'],
                image: dataList[i]['image']);
            events.add(event);
          }
        }
      }
      setState(() {
        dataLoaded = true;
      });
    }
  }



  Widget _buildEventCard(Event event) {
    return InkWell(
      onTap: (){
        Get.to(EventDetails(event : event));
      },
      child: Card(
        margin: EdgeInsets.only(bottom: 16),
        color: Colors.white,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(event.image), // Replace with NetworkImage or AssetImage
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                 // Text(event.ageRange),
                 // Text('Age 20-45'),
                 // SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_month, size: 16),
                      SizedBox(width: 4),
                      Text(event.date),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                    //  Icon(Icons.location_on, size: 16),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          event.location,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('₹ '+event.price, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ElevatedButton(
                        onPressed: () {
                          Get.to(EventDetails(event : event));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text("Book Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                      )
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  //7873246436-sushila malick

  Widget _buildEventShimmer(){
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      color: Colors.white,
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 16, width: 150, color: Colors.grey),
                  SizedBox(height: 8),
                  Container(height: 14, width: 100, color: Colors.grey),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.calendar_month, size: 16, color: Colors.grey[400]),
                      SizedBox(width: 4),
                      Container(height: 14, width: 80, color: Colors.grey),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey[400]),
                      SizedBox(width: 4),
                      Container(height: 14, width: 100, color: Colors.grey),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(height: 16, width: 60, color: Colors.grey),
                      Container(
                        height: 36,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class Event {
  final String id;
  final String title;
  final String ageRange;
  final String date;
  final String location;
  final String price;
  final String image;

  Event({
    required this.id,
    required this.title,
    required this.ageRange,
    required this.date,
    required this.location,
    required this.price,
    required this.image,
  });
}